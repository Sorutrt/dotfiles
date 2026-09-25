#!/usr/bin/env bash
set -euo pipefail

root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)
cd "$root"

activation=$(nix build --no-link --print-out-paths \
  '.#nixosConfigurations.tpe14.config.home-manager.users.sorutrt.home.activationPackage')
upstream_python=$(nix eval --raw --impure --expr '
  let flake = builtins.getFlake (toString ./.);
      pkgs = flake.inputs.nixpkgs-2605.legacyPackages.${builtins.currentSystem};
      hermes = flake.inputs.hermes-agent.packages.${pkgs.stdenv.hostPlatform.system}.default;
  in "${hermes.passthru.hermesVenv}/bin/python3"
')
home_path=$(nix path-info -r "$activation" | while IFS= read -r path; do
  case "$path" in
    *-home-manager-path) printf '%s\n' "$path"; break ;;
  esac
done)

if [[ -z "${home_path:-}" || ! -x "$home_path/bin/hermes" ]]; then
  printf '%s\n' 'hermes runtime boundary: Home Manager path has no hermes launcher' >&2
  exit 1
fi

wrapper=$(readlink -f "$home_path/bin/hermes")
if ! grep -Fq 'hermes-kanban-control-modules' "$wrapper" || ! grep -Fq 'PYTHONPATH' "$wrapper"; then
  printf '%s\n' "hermes runtime boundary: launcher is not the patched-module wrapper: $wrapper" >&2
  exit 1
fi

if ! grep -Fq 'HERMES_RUNTIME_DIR' "$wrapper"; then
  printf '%s\n' "hermes runtime boundary: launcher does not bind runtime state to HERMES_HOME: $wrapper" >&2
  exit 1
fi

module_path=$(sed -n "s|.*\\(/nix/store/[^': ]*-hermes-kanban-control-modules\\).*|\\1|p" "$wrapper" | sort -u | sed -n '1p')
if [[ -z "$module_path" || ! -f "$module_path/hermes_cli/kanban_decompose.py" ]]; then
  printf '%s\n' 'hermes runtime boundary: patched module source is absent from launcher closure' >&2
  exit 1
fi

scratch=$(mktemp -d)
trap 'rm -rf "$scratch"' EXIT
HOME="$scratch/home" HERMES_HOME="$scratch/hermes" HERMES_RUNTIME_DIR="$scratch/hermes/tools" \
  PYTHONPATH="$module_path" "$upstream_python" -c '
from pathlib import Path
from hermes_cli import gateway

root = gateway.PROJECT_ROOT
home = Path(gateway.get_hermes_home())
gateway._prepare_service_launcher()
assert str(root).startswith("/nix/store/"), root
assert Path(__import__("os").environ["HERMES_RUNTIME_DIR"]) == home / "tools"
assert not (root / ".hermes" / "bin").exists()
assert not (home / "bin").exists()
'

printf 'activation=%s\nlauncher=%s\nmodules=%s\ngateway_launcher_root=%s\n' "$activation" "$wrapper" "$module_path" "$scratch/hermes"
