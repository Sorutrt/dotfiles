{ config, pkgs, ... }:

let
  niriConfigFile = "${config.home.homeDirectory}/dotfiles/niri/config.kdl";
in
{
  imports = [
    ../modules/base
    ../modules/agents/codex.nix
    ../modules/agents/hermes.nix
    ../modules/agents/kitesurf.nix
    ../modules/desktop
  ];

  home.username = "sorutrt";
  home.homeDirectory = "/home/sorutrt";
  home.stateVersion = "26.05";

  home.packages = with pkgs; [
    discord
  ];

  home.file.".config/niri/config.kdl".source =
    config.lib.file.mkOutOfStoreSymlink niriConfigFile;
}
