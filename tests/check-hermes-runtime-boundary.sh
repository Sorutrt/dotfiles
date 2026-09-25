#!/usr/bin/env bash
set -euo pipefail

root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)
cd "$root"

activation=$(nix build --no-link --print-out-paths \
  '.#nixosConfigurations.tpe14.config.home-manager.users.sorutrt.home.activationPackage')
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

module_path=$(sed -n "s|.*\\(/nix/store/[^': ]*-hermes-kanban-control-modules\\).*|\\1|p" "$wrapper" | sort -u | sed -n '1p')
if [[ -z "$module_path" || ! -f "$module_path/hermes_cli/kanban_decompose.py" ]]; then
  printf '%s\n' 'hermes runtime boundary: patched module source is absent from launcher closure' >&2
  exit 1
fi

printf 'activation=%s\nlauncher=%s\nmodules=%s\n' "$activation" "$wrapper" "$module_path"
