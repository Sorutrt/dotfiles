{ config, pkgs, ... }:

let
  footConfigFile = "${config.home.homeDirectory}/dotfiles/foot/foot.ini";
in
{
  home.packages = [
    pkgs.foot
  ];

  xdg.configFile."foot/foot.ini".source =
    config.lib.file.mkOutOfStoreSymlink footConfigFile;
}
