{ inputs, pkgs, ... }:

let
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
    inputs.codex-desktop-linux.packages.${pkgs.stdenv.hostPlatform.system}.codex-desktop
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
