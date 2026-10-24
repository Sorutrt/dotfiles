"""Keep Nix-owned Hermes interpreters independent of its writable tool store."""
from functools import wraps
from pathlib import Path


def install_external_nix_runtime():
    from hermes_cli import _launchers

    original = _launchers.resolve_store_python
    if getattr(original, "_hermes_nix_external", False):
        return

    @wraps(original)
    def resolve_store_python(repo_root, *, publication=False):
        # A user's managed Python facts describe tools, not the Nix installation.
        if Path(repo_root).resolve().is_relative_to("/nix/store"):
            return None
        return original(repo_root, publication=publication)

    resolve_store_python._hermes_nix_external = True
    _launchers.resolve_store_python = resolve_store_python


def main():
    install_external_nix_runtime()
    from hermes_cli.main import main as hermes_main
    return hermes_main()


if __name__ == "__main__":
    raise SystemExit(main())
