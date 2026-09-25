"""Run by the packaged wrapper via isolated sitecustomize, never by a live service."""
import json
import os
from pathlib import Path
import subprocess
import sys
from types import SimpleNamespace
from unittest.mock import patch


def check():
    from hermes_cli import gateway, _launchers as launchers
    from hermes_cli import kanban_decompose
    from pm.environments import install_state_dir, store_root

    scratch = Path(os.environ["BOUNDARY_SCRATCH"]).resolve()
    root = gateway.PROJECT_ROOT
    assert str(root).startswith("/nix/store/")
    assert Path(kanban_decompose.__file__).parent.parent == root
    home = Path(gateway.get_hermes_home()).resolve()
    assert home.is_relative_to(scratch), home
    runtime = store_root(root)
    assert runtime.is_relative_to(scratch), runtime
    # A populated PM store is the missing precondition in the former test.
    # Use real fixture files, not a mock of resolve_store_python/root selection.
    if os.environ["BOUNDARY_POPULATED"] == "1":
        (runtime / "fixture-python/bin").mkdir(parents=True)
        (runtime / "fixture-python/bin/python3").symlink_to(sys.executable)
        (runtime / "facts.json").write_text(json.dumps({
            "packages": {"python": {"entry": "fixture-python"}}
        }))
    local = install_state_dir(root) / "bin"
    assert local.is_relative_to(scratch), local
    unit = scratch / "units/hermes-gateway.service"
    original_write = Path.write_text
    published = []
    generated = []
    original_ensure = launchers.ensure_install_launchers

    class Prepared(BaseException):
        pass

    def ensure(repo_root, out_dir):
        # Observe real arguments, then execute the real publication implementation.
        assert repo_root == root
        assert out_dir == local, f"mutable launcher root: {out_dir}; expected {local}"
        paths = original_ensure(repo_root, out_dir)
        published.extend(paths)
        return paths

    def write(path, text, *args, **kwargs):
        if path == unit:
            generated.append(text)
            raise Prepared()  # Stop before unit publication, reload, enable or start.
        return original_write(path, text, *args, **kwargs)

    def forbidden(*args, **kwargs):
        raise AssertionError("live service/process operation forbidden")

    def audit(event, args):
        if event in {"subprocess.Popen", "os.system", "os.kill", "os.killpg", "socket.connect"}:
            forbidden()
        paths = []
        if event == "open" and args[2] & (os.O_WRONLY | os.O_RDWR | os.O_CREAT | os.O_TRUNC):
            paths = [args[0]]
        elif event in {"os.mkdir", "os.remove", "os.rmdir", "os.chmod", "os.chown"}:
            paths = [args[0]]
        elif event == "os.rename":
            paths = args[:2]
        for path in paths:
            if not isinstance(path, int):
                assert Path(path).resolve().is_relative_to(scratch), (event, path)

    # The audit hook stays active through interpreter shutdown; child execution
    # below is separately performed by the shell, not by this installer process.
    sys.addaudithook(audit)
    with (
        patch.object(gateway, "is_managed", return_value=False),
        patch.object(gateway, "_guard_named_profile_under_multiplexer"),
        patch.object(gateway, "_service_mgmt_blocked", return_value=False),
        patch.object(gateway, "_service_backend", return_value="systemd"),
        patch.object(gateway, "refuses_container_user_scope_install", return_value=False),
        patch.object(gateway, "is_wsl", return_value=False),
        patch.object(gateway, "has_legacy_hermes_units", return_value=False),
        patch.object(gateway, "get_systemd_unit_path", return_value=unit),
        # Only the temporary-home safety refusal is bypassed; the unit writer
        # above cannot publish even the scratch unit. Generation remains real.
        patch.object(gateway, "_refuse_temp_home_service_write", return_value=False),
        patch.object(gateway, "_run_systemctl", side_effect=forbidden),
        patch.object(gateway, "systemd_start", side_effect=forbidden),
        patch.object(gateway, "_ensure_linger_enabled", side_effect=forbidden),
        patch.object(subprocess, "Popen", side_effect=forbidden),
        patch.object(launchers, "ensure_install_launchers", side_effect=ensure),
        patch.object(Path, "write_text", new=write),
    ):
        try:
            gateway.gateway_command(SimpleNamespace(
                gateway_command="install", force=True, start_now=True,
                start_on_login=True, system=False, run_as_user=None,
            ))
        except Prepared:
            pass
        else:
            raise AssertionError("standard installer did not reach post-preparation unit boundary")

    assert not unit.exists()
    assert len(published) == len(launchers.ENTRY_POINTS), published
    assert len(generated) == 1
    assert str(local / "hermes") in generated[0], generated[0]
    assert str(root / ".hermes/bin") not in generated[0]
    for path in map(Path, published):
        assert path.parent == local and os.access(path, os.X_OK), path
        assert str(Path(sys.executable)) in path.read_text()
    # Non-Nix/source installations retain their original local and PM contracts.
    source = scratch / "source"
    assert launchers.local_launcher_dir(source) == source / ".hermes/bin"
    expected_python = runtime / "fixture-python/bin/python3"
    assert launchers.resolve_store_python(source) == (
        expected_python if os.environ["BOUNDARY_POPULATED"] == "1" else None
    )
    # Unit generation passes an explicit target home for system-scope installs;
    # preparation uses a context override. Both must select the same directory.
    from hermes_constants import set_hermes_home_override, reset_hermes_home_override
    target_home = scratch / "target-user/.hermes"
    target_command = launchers.installation_command(root, home=target_home)
    token = set_hermes_home_override(target_home)
    try:
        assert target_command == [str(launchers.local_launcher_dir(root) / "hermes")]
        assert Path(target_command[0]).is_relative_to(target_home)
    finally:
        reset_hermes_home_override(token)
    conveniences = scratch / "conveniences"
    for _ in range(2):
        paths = launchers.ensure_install_launchers(root, conveniences)
        assert len(paths) == len(launchers.ENTRY_POINTS), paths
        assert all(launchers._owns_launcher(Path(path), root) for path in paths)
    code = (
        "from pathlib import Path; from hermes_cli import gateway, kanban_decompose; "
        f"assert gateway.PROJECT_ROOT == Path({str(root)!r}); "
        f"assert Path(kanban_decompose.__file__).parent.parent == Path({str(root)!r}); "
        "print('isolated persisted runtime: patched imports preserved')"
    )
    (scratch / "import-command.json").write_text(json.dumps(
        launchers.runtime_command(root, code=code)
    ))
    (scratch / "launcher-path").write_text(str(local / "hermes"))
    print(f"gateway boundary: populated={os.environ['BOUNDARY_POPULATED']} home={home} local={local}; unit/start blocked")


try:
    check()
except BaseException:
    import traceback
    traceback.print_exc()
    sys.stdout.flush()
    sys.stderr.flush()
    os._exit(1)
else:
    sys.stdout.flush()
    os._exit(0)
