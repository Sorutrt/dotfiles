{ pkgs, ... }:

let
  wallpaperSelect = pkgs.writeShellApplication {
    name = "wallpaper-select";
    runtimeInputs = with pkgs; [
      awww
      coreutils
      rofi
    ];
    text = ''
      wallpaper_dir="''${XDG_PICTURES_DIR:-"$HOME/Pictures"}/Wallpaper"

      if [[ ! -d "$wallpaper_dir" ]]; then
        printf 'wallpaper directory not found: %s\n' "$wallpaper_dir" >&2
        exit 1
      fi

      selection="$(
        cd "$wallpaper_dir"
        find . -type f \( \
          -iname '*.avif' -o -iname '*.bmp' -o -iname '*.gif' -o \
          -iname '*.jpeg' -o -iname '*.jpg' -o -iname '*.png' -o \
          -iname '*.svg' -o -iname '*.tga' -o -iname '*.tif' -o \
          -iname '*.tiff' -o -iname '*.webp' \
        \) -printf '%P\n' | LC_ALL=C sort | rofi -dmenu -i -p Wallpaper
      )"

      [[ -n "$selection" ]] || exit 0
      awww img --transition-type random --transition-fps 60 "$wallpaper_dir/$selection"
    '';
  };
in
{
  home.packages = with pkgs; [
    awww
    wallpaperSelect
  ];
}
