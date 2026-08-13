{ pkgs, ... }:

let
  aviutlWinePackage = pkgs.wineWow64Packages.stableFull;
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
        args+=("$(${aviutlWinePackage}/bin/winepath -w "$arg")")
      else
        args+=("$arg")
      fi
    done

    cd "$HOME/aviutl"
    exec ${aviutlWinePackage}/bin/wine "$HOME/aviutl/aviutl.exe" "''${args[@]}"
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
  home.packages = [ aviutlWine ];
}
