{ config, pkgs, ... }:

let
  makoConfigFile = "${config.home.homeDirectory}/dotfiles/mako/config";
in
{
  xdg.configFile."mako/config" = {
    source = config.lib.file.mkOutOfStoreSymlink makoConfigFile;
    onChange = "${pkgs.mako}/bin/makoctl reload || true";
  };

  services.mako.enable = true;
}
