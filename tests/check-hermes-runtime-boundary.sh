#!/usr/bin/env bash
set -euo pipefail

root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)
cd "$root"

activation=${HERMES_BOUNDARY_ACTIVATION:-}
if [[ -z "$activation" ]]; then
  activation=$(nix build --no-link --print-out-paths \
    '.#nixosConfigurations.tpe14.config.home-manager.users.sorutrt.home.activationPackage')
fi
upstream_python=$(nix eval --raw --impure --expr '
  let flake = builtins.getFlake (toString ./.);
      hermes = flake.inputs.hermes-agent.packages.${builtins.currentSystem}.default;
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

module_path=$(sed -n "s|.*\\(/nix/store/[^': ]*-hermes-kanban-control-modules\\).*|\\1|p" "$wrapper" | sort -u | sed -n '1p')
if [[ -z "$module_path" || ! -f "$module_path/hermes_cli/kanban_decompose.py" ]]; then
  printf '%s\n' 'hermes runtime boundary: patched module source is absent from launcher closure' >&2
  exit 1
fi

scratch=$(mktemp -d "${TMPDIR:?}/hermes-gateway-boundary.XXXXXXXX")
trap 'rm -rf "$scratch"' EXIT
mkdir -p "$scratch/probe"
ln -s "$root/tests/hermes_gateway_boundary.py" "$scratch/probe/sitecustomize.py"
for scenario in default profile runtime empty; do
  case_root="$scratch/$scenario"
  mkdir -p "$case_root/home"
  extra=()
  populated=1
  case "$scenario" in
    profile) extra+=("HERMES_HOME=$case_root/home/.hermes/profiles/test") ;;
    runtime) extra+=("HERMES_RUNTIME_DIR=$case_root/custom-tools") ;;
    empty) populated=0 ;;
  esac
  # Use the actual composed wrapper, but sitecustomize runs the guarded
  # standard install handler and exits before the unrestricted CLI starts.
  # --help is a harmless fallback if Python stops loading sitecustomize.
  env -i HOME="$case_root/home" PATH="$PATH" TMPDIR="$case_root" \
    PYTHONDONTWRITEBYTECODE=1 PYTHONPATH="$scratch/probe" \
    BOUNDARY_SCRATCH="$case_root" BOUNDARY_POPULATED="$populated" \
    "${extra[@]}" "$wrapper" --help
  launcher=$(<"$case_root/launcher-path")
  env -i HOME="$case_root/home" PATH="$PATH" PYTHONDONTWRITEBYTECODE=1 \
    "${extra[@]}" "$launcher" --print-runtime-command -- gateway run \
    > "$case_root/runtime-command.json"
  grep -Fq "$module_path" "$case_root/runtime-command.json"
  env -i HOME="$case_root/home" PATH="$PATH" PYTHONDONTWRITEBYTECODE=1 \
    "${extra[@]}" "$upstream_python" -c \
    'import json, subprocess, sys; subprocess.run(json.load(open(sys.argv[1])), check=True)' \
    "$case_root/import-command.json"
done

printf 'activation=%s\nlauncher=%s\nmodules=%s\n' "$activation" "$wrapper" "$module_path"
