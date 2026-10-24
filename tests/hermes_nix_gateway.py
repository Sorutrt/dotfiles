"""Exercise gateway publication boundaries without installing or starting services."""
import json
import os
from pathlib import Path
import runpy
import shlex
import subprocess
import sys
import tempfile
from types import SimpleNamespace
from unittest.mock import patch


def check(adapter):
    with tempfile.TemporaryDirectory(prefix="hermes-nix-gateway-") as directory:
        home = Path(directory)
        runtime = home / ".hermes" / "tools"
        python = runtime / "python-fixture" / "bin" / "python3"
        python.parent.mkdir(parents=True)
        python.write_text("inert fixture; never executed\n")
        (runtime / "facts.json").write_text(json.dumps({
            "packages": {"python": {"entry": "python-fixture"}},
        }))
        os.environ.update(HOME=str(home), HERMES_HOME=str(home / ".hermes"),
                          HERMES_RUNTIME_DIR=str(runtime))
        from hermes_cli import _launchers, gateway

        root = gateway.PROJECT_ROOT
        assert root.resolve().is_relative_to("/nix/store"), root
        ordinary_root = home / "checkout"
        assert _launchers.resolve_store_python(ordinary_root) == python
        namespace = runpy.run_path(str(adapter), run_name="hermes_nix_test")
        namespace["install_external_nix_runtime"]()
        namespace["install_external_nix_runtime"]()  # Idempotent setup.
        assert _launchers.resolve_store_python(root) is None
        assert _launchers.resolve_store_python(root, publication=True) is None
        assert _launchers.resolve_store_python(ordinary_root) == python
        assert _launchers.resolve_store_python(ordinary_root, publication=True) == python
        with patch.object(_launchers, "ensure_install_launchers") as publish:
            gateway._prepare_service_launcher()
            publish.assert_not_called()
        assert gateway.get_python_path() == sys.executable
        with patch.object(gateway, "_append_node_dir_for_service"), \
                patch.object(gateway, "load_gateway_config", return_value=SimpleNamespace(systemd_watchdog_seconds=0)):
            unit = gateway.generate_systemd_unit()
        assert f'ExecStart="{sys.executable}"' in unit
        assert '"gateway" "run"' in unit
        assert str(root / ".hermes" / "bin") not in unit
        # The generated service uses upstream's isolated external-interpreter
        # startup. Exercise that exact bootstrap with imports only, never run.
        argv = _launchers.runtime_command(
            root, home=home / ".hermes",
            code="import sys; import hermes_cli.gateway; print(sys.executable)")
        completed = subprocess.run(argv, check=True, text=True, capture_output=True,
                                   cwd=home, timeout=30)
        assert completed.stdout.strip() == sys.executable, completed.stdout
        assert not (root / ".hermes" / "bin").exists()
        print("Nix gateway: populated tool facts preserved; no source launcher publication; isolated startup passed")


if __name__ == "__main__":
    # Read only the generated wrapper's exec argv, without evaluating shell.
    wrapper = Path(sys.argv[1])
    argv = next(shlex.split(line) for line in wrapper.read_text().splitlines()
                if line.startswith("exec "))
    adapter = next(Path(arg) for arg in argv if arg.endswith("-hermes-launch.py"))
    check(adapter)
