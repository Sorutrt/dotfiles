#!/usr/bin/env bash
set -euo pipefail

root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)
cd "$root"

upstream_source=$(nix eval --raw --impure --expr '
  let flake = builtins.getFlake (toString ./.);
      pkgs = flake.inputs.nixpkgs-2605.legacyPackages.${builtins.currentSystem};
      hermes = flake.inputs.hermes-agent.packages.${pkgs.stdenv.hostPlatform.system}.default;
  in "${hermes.passthru.hermesVenv}/${hermes.passthru.python.sitePackages}"
')
pytest_package=$(nix build --no-link --print-out-paths --impure --expr '
  let flake = builtins.getFlake (toString ./.);
  in flake.inputs.nixpkgs-2605.legacyPackages.${builtins.currentSystem}.python314Packages.pytest
')

HERMES_UPSTREAM_SOURCE="$upstream_source" PYTHONPATH="$upstream_source${PYTHONPATH:+:$PYTHONPATH}" \
  "$pytest_package/bin/pytest" -q \
    tests/test_hermes_kanban_decompose_patch.py \
    tests/test_hermes_reviewer_cost_patches.py
nix build --no-link --print-out-paths \
  '.#nixosConfigurations.tpe14.config.home-manager.users.sorutrt.home.activationPackage'
"$root/tests/check-hermes-runtime-boundary.sh"
