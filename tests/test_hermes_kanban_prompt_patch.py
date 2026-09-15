from __future__ import annotations

import os
from types import SimpleNamespace
from unittest.mock import patch

import pytest


WORKER_MARKER = "# Kanban task execution protocol"


def _agent(**overrides: object) -> SimpleNamespace:
    values: dict[str, object] = {
        "load_soul_identity": False,
        "skip_context_files": True,
        "valid_tool_names": {"kanban_show"},
        "_task_completion_guidance": False,
        "_tool_use_enforcement": False,
        "_environment_probe": False,
        "_memory_store": None,
        "_memory_manager": None,
        "model": "",
        "provider": "",
        "platform": "cli",
        "pass_session_id": False,
        "session_id": "",
        "_emit_status": lambda *_args, **_kwargs: None,
    }
    values.update(overrides)
    return SimpleNamespace(**values)


def _composed_prompt(agent: SimpleNamespace) -> str:
    from agent.system_prompt import build_system_prompt

    with (
        patch("agent.prompt_builder.load_soul_md", return_value=""),
        patch("agent.prompt_builder.build_environment_hints", return_value=""),
        patch("agent.prompt_builder.build_context_files_prompt", return_value=""),
    ):
        return build_system_prompt(agent)


@pytest.mark.parametrize("task_id", [None, "", "   "])
def test_fallback_omits_worker_guidance_without_nonempty_task(monkeypatch: pytest.MonkeyPatch, task_id: str | None) -> None:
    if task_id is None:
        monkeypatch.delenv("HERMES_KANBAN_TASK", raising=False)
    else:
        monkeypatch.setenv("HERMES_KANBAN_TASK", task_id)

    prompt = _composed_prompt(_agent())

    assert WORKER_MARKER not in prompt


def test_fallback_includes_worker_guidance_with_task(monkeypatch: pytest.MonkeyPatch) -> None:
    monkeypatch.setenv("HERMES_KANBAN_TASK", "t_real")

    prompt = _composed_prompt(_agent())

    assert WORKER_MARKER in prompt


@pytest.mark.parametrize("task_id", [None, "", "   "])
def test_cached_initialization_omits_worker_guidance_without_nonempty_task(
    monkeypatch: pytest.MonkeyPatch, task_id: str | None
) -> None:
    if task_id is None:
        monkeypatch.delenv("HERMES_KANBAN_TASK", raising=False)
    else:
        monkeypatch.setenv("HERMES_KANBAN_TASK", task_id)

    from agent.agent_init import _load_tools

    agent = SimpleNamespace(quiet_mode=True)
    tools = [{"function": {"name": "kanban_show"}}]
    with patch("model_tools.get_tool_definitions", return_value=tools):
        _load_tools(agent, enabled_toolsets=None, disabled_toolsets=None)

    assert agent._kanban_worker_guidance == ""


def test_cached_initialization_includes_worker_guidance_with_task(monkeypatch: pytest.MonkeyPatch) -> None:
    monkeypatch.setenv("HERMES_KANBAN_TASK", "t_real")

    from agent.agent_init import _load_tools

    agent = SimpleNamespace(quiet_mode=True)
    tools = [{"function": {"name": "kanban_show"}}]
    with patch("model_tools.get_tool_definitions", return_value=tools):
        _load_tools(agent, enabled_toolsets=None, disabled_toolsets=None)

    assert WORKER_MARKER in agent._kanban_worker_guidance
