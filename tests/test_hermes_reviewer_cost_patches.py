from __future__ import annotations

import json
import os
from pathlib import Path
import shutil
import subprocess
import sys

import pytest

ROOT = Path(__file__).parents[1]
PATCHES = ROOT / "home/modules/agents/patches"


@pytest.fixture(scope="module")
def overlay(tmp_path_factory):
    lock = json.loads((ROOT / "flake.lock").read_text())
    assert lock["nodes"]["hermes-agent"]["locked"]["rev"] == "b81c5811b7c37c048b8729db00a7f1c23e3a0432"
    source = Path(os.environ["HERMES_UPSTREAM_SOURCE"])
    target = tmp_path_factory.mktemp("cost-overlay")
    for name in ("agent", "hermes_cli", "tools"):
        shutil.copytree(source / name, target / name)
    for name in ("cli.py", "hermes_bootstrap.py"):
        shutil.copy2(source / name, target / name)
    for path in target.rglob("*"):
        path.chmod(0o755 if path.is_dir() else 0o644)
    for name in ("hermes-kanban-decompose-sticky-triage.patch", "hermes-review-cost-controls.patch"):
        result = subprocess.run(["patch", "-p1", "-d", str(target), "-i", str(PATCHES / name)], capture_output=True, text=True)
        assert result.returncode == 0, result.stdout + result.stderr
    return target


def run(overlay, tmp_path, code):
    env = {k: v for k, v in os.environ.items() if not k.startswith("HERMES_")}
    env.update(HERMES_HOME=str(tmp_path), HERMES_KANBAN_DB=str(tmp_path / "board.db"),
               PYTHONPATH=f"{overlay}:{os.environ.get('PYTHONPATH', '')}")
    result = subprocess.run([sys.executable, "-c", code], env=env, capture_output=True, text=True, timeout=60)
    assert result.returncode == 0, result.stdout + result.stderr


@pytest.mark.parametrize("status", [402, 429])
def test_provider_error_stops_before_recovery(overlay, tmp_path, status):
    run(overlay, tmp_path, f'''
import os, inspect
from types import SimpleNamespace
from unittest.mock import Mock, patch
from agent.turn_api_error import handle_api_error
from hermes_cli import kanban_db as kb, kanban_db_connect as kbc, kanban_db_dispatch as dispatch
import cli
with kbc.connect() as conn:
    tid = kb.create_task(conn, title="provider gate", assignee="reviewer", goal_mode=True)
    task = kb.claim_task(conn, tid)
    os.environ.update(HERMES_KANBAN_TASK=tid, HERMES_KANBAN_RUN_ID=str(task.current_run_id), HERMES_KANBAN_GOAL_MODE="1")
    error = Exception("HTTP {status}: exact provider failure, manual resume only")
    error.status_code = {status}
    agent = Mock(thinking_callback=None, provider="test", model="test", base_url="https://test.invalid")
    args = {{k: None for k in inspect.signature(handle_api_error).parameters if k != "agent"}}
    args.update(api_error=error, messages=[], api_messages=[], api_call_count=1, approx_tokens=1, retry_count=0, max_retries=3)
    with patch("agent.turn_api_error.recover_before_classification", side_effect=AssertionError("provider must not enter recovery")) as before, patch("agent.turn_api_error.recover_after_classification", side_effect=AssertionError("provider must not rotate/fallback")) as after:
        verdict = handle_api_error(agent, **args)
    assert verdict.action == "return", verdict
    assert verdict.result["error"] == str(error)
    assert verdict.result["failed"] and not verdict.result["failure_retryable"]
    before.assert_not_called(); after.assert_not_called()
    assert cli._single_query_exit_code(verdict.result) == kb.KANBAN_RATE_LIMIT_EXIT_CODE
    dispatch.detect_crashed_workers(conn)
    assert kb.get_task(conn, tid).status == "blocked"
    assert kb.get_task(conn, tid).consecutive_failures == 0
    assert len(kb.list_runs(conn, tid)) == 1
    assert str(error) in kb.list_runs(conn, tid)[0].summary
    assert kb.claim_task(conn, tid) is None
    fake = SimpleNamespace(agent=Mock(), conversation_history=[], session_id="test")
    fake.agent.run_conversation.return_value = verdict.result
    with patch.object(cli, "_run_kanban_goal_loop_q") as judge:
        try: cli._run_quiet_single_query(fake, "test")
        except SystemExit as exc: assert exc.code == kb.KANBAN_RATE_LIMIT_EXIT_CODE
        else: raise AssertionError("worker did not exit")
    judge.assert_not_called()
''')


def test_reclaim_provider_sentinel_and_normal_crash(overlay, tmp_path):
    run(overlay, tmp_path, '''
import os
from unittest.mock import patch
from hermes_cli import kanban_db as kb, kanban_db_connect as kbc, kanban_db_dispatch as d
os.environ["HERMES_KANBAN_CRASH_GRACE_SECONDS"] = "0"
with kbc.connect() as conn, patch.object(d, "_worker_alive", return_value=False):
    for code, expected in [(kb.KANBAN_RATE_LIMIT_EXIT_CODE, "blocked"), (1, "ready")]:
        tid = kb.create_task(conn, title="exit", assignee="reviewer")
        kb.claim_task(conn, tid)
        conn.execute("UPDATE tasks SET worker_pid=76543 WHERE id=?", (tid,)); conn.commit()
        d._record_worker_exit(76543, code << 8)
        d.detect_crashed_workers(conn)
        assert kb.get_task(conn, tid).status == expected
        assert len(kb.list_runs(conn, tid)) == 1
        if expected == "blocked":
            assert kb.get_task(conn, tid).block_kind == "needs_input"
            d.detect_crashed_workers(conn)
            assert kb.claim_task(conn, tid) is None
''')


def test_overlay_wiring():
    module = (ROOT / "home/modules/agents/hermes.nix").read_text()
    assert "hermes-review-cost-controls.patch" in module
    assert "${upstreamHermesSitePackages}/cli.py" in module
    assert "${upstreamHermesSitePackages}/hermes_bootstrap.py" in module
    assert "hermes-kanban-worker-guidance-task-env.patch" not in module


def test_reviewer_context_and_unchanged_coder(overlay, tmp_path):
    run(overlay, tmp_path, '''
from unittest.mock import patch
from hermes_cli import kanban_db as kb, kanban_db_connect as kbc
with kbc.connect() as conn:
    parent = kb.create_task(conn, title="parent", assignee="coder")
    kb.claim_task(conn, parent)
    kb.complete_task(conn, parent, summary="handoff", metadata={"exact_revision":"exact123", "direct_parent":"base123", "changed_files":["x"], "tests":["passed"], "unresolved":[], "huge_noise":"noise" * 1000})
    for role in ["reviewer", "coder"]:
        old = kb.create_task(conn, title="role history", assignee=role)
        kb.claim_task(conn, old); kb.complete_task(conn, old, summary="ROLE_HISTORY")
        tid = kb.create_task(conn, title="check", body="SAFETY: no activation", assignee=role, parents=[parent])
        for i in range(3):
            kb.claim_task(conn, tid); kb.block_task(conn, tid, reason=f"ATTEMPT_{i}", kind=["needs_input", "capability", "needs_input"][i]); kb.unblock_task(conn, tid)
        kb.add_comment(conn, tid, "operator", "Provider failure; manual resume required: unique HTTP 429 note")
        for i in range(15): kb.add_comment(conn, tid, "operator", f"COMMENT_{i}:" + "x"*3000)
        text = kb.build_worker_context(conn, tid)
        assert "SAFETY: no activation" in text
        if role == "reviewer":
            assert "Recent work" not in text and "ROLE_HISTORY" not in text
            assert "ATTEMPT_0" not in text and "ATTEMPT_1" not in text and "ATTEMPT_2" in text, text
            assert "huge_noise" not in text and "exact123" in text and "base123" in text
            assert "unique HTTP 429 note" in text and text.count("unique HTTP 429 note") == 1
            assert len(text) < 12000
        else:
            # Original formatter composition must remain byte-for-byte identical.
            lines=[]
            task=kb.get_task(conn,tid)
            with patch.object(kb.time,"time",return_value=1000):
                text=kb.build_worker_context(conn,tid)
                kb._ctx_header(lines,task); kb._ctx_attachments(lines,kb.list_attachments(conn,tid))
                kb._ctx_prior_attempts(lines,conn,tid,1000); kb._ctx_parent_results(lines,conn,tid,1000)
                kb._ctx_role_history(lines,conn,task,1000); kb._ctx_comments(lines,kb.list_comments(conn,tid),1000)
            assert text == "\\n".join(lines).rstrip()+"\\n"
''')


@pytest.mark.parametrize("cap", [8, 12, 15, None])
@pytest.mark.parametrize("goal", [True, False])
def test_spawn_budget(overlay, tmp_path, cap, goal):
    run(overlay, tmp_path, f'''
from unittest.mock import patch
from types import SimpleNamespace
from hermes_cli import kanban_db as kb, kanban_db_connect as kbc, kanban_db_dispatch as d
import os
with kbc.connect() as conn:
    tid=kb.create_task(conn,title="budget",assignee="default",goal_max_turns={cap!r},goal_mode={goal!r})
    task=kb.claim_task(conn,tid)
    os.environ["HERMES_MAX_ITERATIONS"]="999"
    with patch.object(d,"_retag_legacy_worker_sessions"), patch.object(d,"_restart_safe_worker_argv",side_effect=lambda t,c:c), patch.object(d.subprocess,"Popen",return_value=SimpleNamespace(pid=5432)) as spawn:
        d._default_spawn(task,os.environ["HERMES_HOME"])
    env=spawn.call_args.kwargs["env"]
    assert env.get("HERMES_MAX_ITERATIONS") == {str(cap) if cap is not None else None!r}
    assert env.get("HERMES_KANBAN_GOAL_MODE") == {('1' if goal else None)!r}
    import cli
    with patch.dict(os.environ, env, clear=True), patch.object(cli, "CLI_CONFIG", {{"agent":{{"max_turns":150}}}}):
        instance=SimpleNamespace()
        cli.HermesCLI._init_turn_limits(instance,None,None)
        assert instance.max_turns == {cap if cap is not None else 150}
''')


@pytest.mark.parametrize("value", [16000, None])
def test_cli_passes_max_tokens_to_agent(overlay, tmp_path, value):
    run(overlay, tmp_path, f'''
from unittest.mock import Mock, patch
import cli
from hermes_cli.cli_agent_setup_mixin import CLIAgentSetupMixin
fake=Mock(agent=None,config={{"model":{{"max_tokens":{value!r}}}}},_resumed=False,_session_db=Mock(),_pending_title=None)
fake._single_query_mode=True
with patch.object(cli,"_prepare_deferred_agent_startup"), patch("hermes_cli.mcp_startup.ensure_mcp_discovery_before_agent_build"), patch("run_agent.AIAgent") as agent:
    assert CLIAgentSetupMixin._init_agent(fake,runtime_override={{"provider":"test"}})
    assert agent.call_args.kwargs.get("max_tokens") == {value!r}, agent.call_args
    assert "max_tokens" in agent.call_args.kwargs, agent.call_args
    from agent.transports.chat_completions import _apply_max_tokens
    outgoing={{}}
    _apply_max_tokens(outgoing, "test-model", None,
                      {{"max_tokens":agent.call_args.kwargs["max_tokens"], "max_tokens_param_fn":lambda n:{{"max_tokens":n}}}},
                      profile_max=64000)
    assert outgoing["max_tokens"] == {value if value is not None else 64000}
''')


def test_card_budget_survives_goal_turns(overlay, tmp_path):
    run(overlay, tmp_path, '''
import os
from unittest.mock import Mock
from agent.iteration_budget import IterationBudget
from agent.turn_context import _reset_per_turn_agent_state
agent=Mock(max_iterations=8,api_mode="anthropic_messages",_compression_warning=None)
agent.iteration_budget=IterationBudget(8)
agent.iteration_budget.consume()
os.environ.update(HERMES_KANBAN_TASK="task",HERMES_MAX_ITERATIONS="8")
_reset_per_turn_agent_state(agent)
assert agent.iteration_budget.remaining == 7
from unittest.mock import patch
from agent.turn_iteration_prep import begin_iteration
while agent.iteration_budget.consume(): pass
agent._budget_grace_call=True
agent._interrupt_requested=False
agent._drain_pending_redirect.return_value=None
with patch("agent.conversation_loop._review_input_budget_exhausted",return_value=False):
    verdict=begin_iteration(agent,messages=[],conversation_history=[],original_user_message="test",api_call_count=8,interrupted=False,_turn_exit_reason=None)
assert verdict.action == "break" and verdict._turn_exit_reason == "budget_exhausted"
os.environ.pop("HERMES_MAX_ITERATIONS")
_reset_per_turn_agent_state(agent)
assert agent.iteration_budget.remaining == 8
''')
