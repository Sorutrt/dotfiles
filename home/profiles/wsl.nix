{ ... }:

{
  imports = [
    ../modules/base
    ../modules/agents/codex.nix
    ../modules/agents/kitesurf.nix
  ];

  home.username = "nixos";
  home.homeDirectory = "/home/nixos";
  home.stateVersion = "26.05";
}
