from __future__ import annotations

import os
import shutil
import subprocess
import sys
from pathlib import Path


REPO_ROOT = Path(__file__).parents[1]
PATCH_PATH = REPO_ROOT / "home/modules/agents/patches/hermes-kanban-decompose-sticky-triage.patch"
NIX_MODULE = REPO_ROOT / "home/modules/agents/hermes.nix"


def test_sticky_triage_patch_excludes_only_blocked_recurrence_tasks(tmp_path: Path) -> None:
    """The deployed overlay must leave ordinary triage work eligible to decompose."""
    # Always patch pristine pinned source, even when pytest imports the built overlay.
    site_packages = Path(os.environ["HERMES_UPSTREAM_SOURCE"])
    overlay = tmp_path / "site-packages"
    shutil.copytree(site_packages / "hermes_cli", overlay / "hermes_cli")
    (overlay / "hermes_cli").chmod(0o755)
    (overlay / "hermes_cli/kanban_decompose.py").chmod(0o644)

    applied = subprocess.run(
        ["patch", "-p1", "-d", str(overlay), "-i", str(PATCH_PATH)],
        check=False,
        capture_output=True,
        text=True,
    )
    assert applied.returncode == 0, applied.stdout + applied.stderr

    check = """
from contextlib import contextmanager
from types import SimpleNamespace
from unittest.mock import patch
from hermes_cli import kanban_decompose as decompose

@contextmanager
def connection():
    yield object()

ordinary = SimpleNamespace(id="ordinary", block_kind=None)
sticky_human_gate = SimpleNamespace(id="sticky", block_kind="needs_input")
with patch.object(decompose.kbc, "connect_closing", connection), patch.object(
    decompose.kb, "list_tasks", return_value=[ordinary, sticky_human_gate]
):
    assert decompose.list_triage_ids() == ["ordinary"]
"""
    environment = os.environ | {"PYTHONPATH": f"{overlay}:{os.environ.get('PYTHONPATH', '')}"}
    result = subprocess.run(
        [sys.executable, "-c", check],
        check=False,
        capture_output=True,
        text=True,
        env=environment,
    )
    assert result.returncode == 0, result.stdout + result.stderr

    assert PATCH_PATH.name in NIX_MODULE.read_text()
