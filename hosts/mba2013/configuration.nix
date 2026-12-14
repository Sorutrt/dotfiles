{ config, pkgs, ... }:

{
  imports = [
    ../workstation.nix
  ];

  boot.loader.efi.canTouchEfiVariables = false;

  networking.hostName = "mba2013-nixos";

  console.keyMap = "jp106";

  fonts = {
    packages = with pkgs; [
      plemoljp
    ];
    fontconfig.defaultFonts.monospace = [ "plemoljp" ];
  };

  services.thermald.enable = true;

  nixpkgs.config.allowInsecurePredicate =
    pkg: builtins.elem (pkgs.lib.getName pkg) [ "broadcom-sta" ];

  boot.extraModulePackages = with config.boot.kernelPackages; [
    broadcom_sta
  ];
  boot.kernelModules = [ "wl" ];
  boot.blacklistedKernelModules = [
    "b43"
    "bcma"
    "brcmsmac"
    "ssb"
  ];
}
