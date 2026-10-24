#!/usr/bin/env bash
set -euo pipefail
root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)
cd "$root"
package=$(nix build --no-link --print-out-paths --impure --expr '
  let flake = builtins.getFlake (toString ./.);
      packages = flake.nixosConfigurations.tpe14.config.home-manager.users.sorutrt.home.packages;
  in builtins.head (builtins.filter (p: builtins.match "hermes-agent-.*" p.name != null) packages)
')
HERMES_BOUNDARY_PACKAGE="$package" "$root/tests/check-hermes-runtime-boundary.sh"
