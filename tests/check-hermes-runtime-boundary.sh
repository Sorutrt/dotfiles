#!/usr/bin/env bash
set -euo pipefail
root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)
if [[ -z "${HERMES_BOUNDARY_PACKAGE:-}" ]]; then
  exec "$root/tests/check-hermes-package.sh"
fi
wrapper="$HERMES_BOUNDARY_PACKAGE/bin/hermes"
if rg -q 'hermes-kanban-control-modules|hermes-agent-patched|hermes_budget' "$wrapper"; then
  printf '%s\n' 'global Hermes still includes project-specific controls' >&2
  exit 1
fi
scratch=$(mktemp -d)
trap 'rm -rf "$scratch"' EXIT
# No credentials, project state, or paid calls are needed for CLI help.
env -i HOME="$scratch" PATH="$PATH" TMPDIR="$scratch" "$wrapper" --help > "$scratch/help"
rg -q 'usage:|Usage:' "$scratch/help"
runtime_python=$(sed -n "s/^export HERMES_PYTHON='\([^']*\)'$/\1/p" "$wrapper")
[[ -x "$runtime_python" ]]
env -i HOME="$scratch" PATH="$PATH" TMPDIR="$scratch" \
  "$runtime_python" "$root/tests/hermes_nix_gateway.py" "$wrapper"
printf 'global Hermes runtime boundary: %s\n' "$wrapper"
