{ config, pkgs, ... }:

let
  niriConfigFile = "${config.home.homeDirectory}/dotfiles/niri/tpe14.kdl";
  waybarConfigFile = "${config.home.homeDirectory}/dotfiles/waybar/config.jsonc";
  waybarCssFile = "${config.home.homeDirectory}/dotfiles/waybar/style.css";
  discordCanaryWayland = pkgs.symlinkJoin {
    name = "discord-canary-wayland";
    paths = [ pkgs.unstable.discord-canary ];
    nativeBuildInputs = [ pkgs.makeWrapper ];
    postBuild = ''
      wrapProgram "$out/bin/DiscordCanary" \
        --add-flags "--ozone-platform=wayland" \
        --add-flags "--enable-wayland-ime" \
        --add-flags "--wayland-text-input-version=3"
      ln -s DiscordCanary "$out/bin/discord"
    '';
  };
  aviutlLocales = pkgs.glibcLocales.override {
    allLocales = false;
    locales = [
      "C.UTF-8/UTF-8"
      "en_US.UTF-8/UTF-8"
      "ja_JP.UTF-8/UTF-8"
    ];
  };
  aviutlWine = pkgs.runCommand "aviutl-wine" { } ''
    mkdir -p "$out/bin" "$out/share/applications"

    cat > "$out/bin/aviutl-wine" <<'EOF'
    #!${pkgs.runtimeShell}
    export WINEPREFIX="$HOME/.local/share/wineprefixes/aviutl"
    export WINEDEBUG=-all
    export LOCALE_ARCHIVE="${aviutlLocales}/lib/locale/locale-archive"
    export LOCALE_ARCHIVE_2_27="$LOCALE_ARCHIVE"
    export LANG=ja_JP.UTF-8
    export LC_ALL=ja_JP.UTF-8

    args=()
    for arg in "$@"; do
      if [[ "$arg" = /* && -e "$arg" ]]; then
        args+=("$(${pkgs.wineWow64Packages.stable}/bin/winepath -w "$arg")")
      else
        args+=("$arg")
      fi
    done

    cd "$HOME/aviutl"
    exec ${pkgs.wineWow64Packages.stable}/bin/wine "$HOME/aviutl/aviutl.exe" "''${args[@]}"
    EOF
    chmod +x "$out/bin/aviutl-wine"

    cat > "$out/share/applications/aviutl.desktop" <<'EOF'
    [Desktop Entry]
    Type=Application
    Name=AviUtl
    Comment=Wine で AviUtl を起動
    Exec=aviutl-wine %F
    Terminal=false
    Categories=AudioVideo;Video;
    StartupNotify=true
    EOF
  '';
in
{
  imports = [
    ../modules/base
    ../modules/agents/codex.nix
    ../modules/agents/hermes.nix
    ../modules/agents/kitesurf.nix
    ../modules/desktop
    ../modules/voxtype
  ];

  home.username = "sorutrt";
  home.homeDirectory = "/home/sorutrt";
  home.stateVersion = "26.05";

  home.packages = with pkgs; [
    aviutlWine
    discordCanaryWayland
    xwayland-satellite
    obsidian
    onlyoffice-desktopeditors
    obs-studio
  ];

  xdg.configFile = {
    "niri/config.kdl" = {
      force = true;
      source = config.lib.file.mkOutOfStoreSymlink niriConfigFile;
    };
    "waybar/config.jsonc" = {
      force = true;
      source = config.lib.file.mkOutOfStoreSymlink waybarConfigFile;
    };
    "waybar/style.css" = {
      force = true;
      source = config.lib.file.mkOutOfStoreSymlink waybarCssFile;
    };
  };
}
