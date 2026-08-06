{ config, pkgs, ... }:

let
  copyqConfigFile = "${config.home.homeDirectory}/dotfiles/copyq/copyq.conf";
in
{
  xdg.configFile."copyq/copyq.conf" = {
    force = true;
    source = config.lib.file.mkOutOfStoreSymlink copyqConfigFile;
  };

  services.copyq = {
    enable = true;
    forceXWayland = false;
  };

  systemd.user.services.copyq.Service = {
    Environment = [
      "QT_QPA_PLATFORM=wayland"
    ];
    ExecStartPost = [
      "${pkgs.copyq}/bin/copyq eval \"while (size()) remove(0)\""
    ];
  };
}
