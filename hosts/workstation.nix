{ inputs, pkgs, ... }:

let
  firefoxNightly = inputs.firefox-nightly.packages.${pkgs.stdenv.hostPlatform.system}.firefox-nightly-bin;
  firefoxPlatform = {
    x86_64-linux = "linux-x86_64";
    aarch64-linux = "linux-aarch64";
  }.${pkgs.stdenv.hostPlatform.system};
  # Match the language pack to the Nightly build pinned by flake.lock.
  firefoxJapaneseLanguagePack = builtins.replaceStrings
    [ "-mozilla-central/" ".en-US.${firefoxPlatform}.tar.xz" ]
    [ "-mozilla-central-l10n/${firefoxPlatform}/xpi/" ".ja.langpack.xpi" ]
    firefoxNightly.unwrapped.src.url;
in
{
  boot.loader.systemd-boot.enable = true;

  security.sudo.wheelNeedsPassword = true;

  networking.networkmanager.enable = true;
  time.timeZone = "Asia/Tokyo";

  i18n = {
    defaultLocale = "ja_JP.UTF-8";
    inputMethod = {
      enable = true;
      type = "fcitx5";
      fcitx5.addons = with pkgs; [
        fcitx5-mozc
      ];
    };
  };

  fonts = {
    packages = with pkgs; [
      noto-fonts-cjk-sans
    ];
    fontconfig = {
      enable = true;
      antialias = true;
      hinting.enable = true;
      defaultFonts.sansSerif = [
        "Noto Sans"
        "Noto Sans CJK JP"
      ];
    };
  };

  services.power-profiles-daemon.enable = true;

  services.smartd.enable = true;

  services.keyd = {
    enable = true;
    keyboards.default.settings = {
      main.space = "overload(navigation, space)";
      navigation = {
        h = "left";
        j = "down";
        k = "up";
        l = "right";
      };
    };
  };

  users.users.sorutrt = {
    isNormalUser = true;
    extraGroups = [ "wheel" "networkmanager" ];
  };

  programs = {
    firefox = {
      enable = true;
      package = firefoxNightly;
      policies = (builtins.fromJSON (builtins.readFile ../firefox/policies.json)).policies // {
        ExtensionSettings."langpack-ja@firefox.mozilla.org" = {
          installation_mode = "normal_installed";
          install_url = firefoxJapaneseLanguagePack;
        };
      };
    };
    niri.enable = true;
  };

  security.pam.services.gtklock = {};

  environment.systemPackages = with pkgs; [
    vim
    git
    wget
    curl
    pciutils
    usbutils
    smartmontools
    rofi
    gtklock
  ];

  environment.sessionVariables = {
    GTK_IM_MODULE = "fcitx";
    QT_IM_MODULE = "fcitx";
    XMODIFIERS = "@im=fcitx";
    INPUT_METHOD = "fcitx";
    SDL_IM_MODULE = "fcitx";
    GLFW_IM_MODULE = "ibus";
  };

  hardware.enableRedistributableFirmware = true;
}
