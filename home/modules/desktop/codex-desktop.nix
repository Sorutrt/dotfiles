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
in
{
  home.packages = [ codexDesktopWayland ];
}
