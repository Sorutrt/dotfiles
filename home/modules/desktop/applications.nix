{ inputs, pkgs, ... }:

let
  codexDesktop = inputs.codex-desktop-linux.packages.${pkgs.stdenv.hostPlatform.system}.codex-desktop;
  codexDesktopWayland = pkgs.symlinkJoin {
    name = "codex-desktop-wayland";
    paths = [ codexDesktop ];
    nativeBuildInputs = [ pkgs.makeWrapper ];
    postBuild = ''
      rm $out/bin/codex-desktop
      makeWrapper ${codexDesktop}/bin/codex-desktop $out/bin/codex-desktop \
        --set NIXOS_OZONE_WL 1

      rm $out/share/applications/codex-desktop.desktop
      substitute ${codexDesktop}/share/applications/codex-desktop.desktop \
        $out/share/applications/codex-desktop.desktop \
        --replace-fail ${codexDesktop}/bin/codex-desktop $out/bin/codex-desktop
    '';
  };
  mozcTool = pkgs.writeShellScriptBin "mozc_tool" ''
    exec ${pkgs.mozc}/lib/mozc/mozc_tool "$@"
  '';
  logisimEvolution = pkgs.symlinkJoin {
    name = "logisim-evolution-wayland";
    paths = [ pkgs.logisim-evolution ];
    nativeBuildInputs = [ pkgs.makeWrapper ];
    postBuild = ''
      rm $out/bin/logisim-evolution
      makeWrapper ${pkgs.logisim-evolution}/bin/logisim-evolution $out/bin/logisim-evolution \
        --set _JAVA_AWT_WM_NONREPARENTING 1
    '';
  };
in
{
  home.packages = with pkgs; [
    brightnessctl
    bottom
    brave
    codexDesktopWayland
    imagemagick
    libnotify
    mozcTool
    playerctl
    wl-clipboard
    inputs.waybar.packages.${pkgs.stdenv.hostPlatform.system}.waybar
    kdePackages.dolphin
    logisimEvolution
    mpv
  ];
}
