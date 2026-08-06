{ config, pkgs, ... }:

let
  dotfilesDir = "${config.home.homeDirectory}/dotfiles";
  gtklockLock = pkgs.writeShellApplication {
    name = "gtklock-lock";
    runtimeInputs = with pkgs; [
      awww
      coreutils
      gawk
      gtklock
      imagemagick
    ];
    text = ''
      cache_dir="''${XDG_CACHE_HOME:-"$HOME/.cache"}/gtklock"
      background="$cache_dir/background.png"
      cache_state="$cache_dir/background.state"
      wallpaper="$(awww query | awk -F 'currently displaying: image: ' '/currently displaying: image:/ { print $2; exit }')"

      if [[ -z "$wallpaper" || ! -f "$wallpaper" ]]; then
        printf 'could not determine the current awww wallpaper\n' >&2
        exit 1
      fi

      mkdir -p "$cache_dir"
      cache_key="v1:$wallpaper:$(stat -c '%s:%Y' "$wallpaper")"
      state_tmp="$(mktemp "$cache_dir/background.state.XXXXXX")"
      printf '%s\n' "$cache_key" > "$state_tmp"

      if [[ ! -s "$background" || ! -f "$cache_state" ]] || ! cmp -s "$state_tmp" "$cache_state"; then
        background_tmp="$(mktemp --suffix=.png "$cache_dir/background.XXXXXX")"
        trap 'rm -f "$state_tmp" "$background_tmp"' EXIT

        dimensions="$(identify -format '%wx%h' "$wallpaper")"
        magick "$wallpaper" -resize 50% -blur 0x12 -resize "$dimensions!" \
          -fill '#2b3339' -colorize 18 "$background_tmp"
        mv "$background_tmp" "$background"
        mv "$state_tmp" "$cache_state"
        trap - EXIT
      else
        rm "$state_tmp"
      fi

      exec gtklock --background="$background"
    '';
  };
in
{
  home.packages = [
    gtklockLock
  ];

  xdg.configFile = {
    "gtklock/config.ini".source =
      config.lib.file.mkOutOfStoreSymlink "${dotfilesDir}/gtklock/config.ini";
    "gtklock/layout.ui".source =
      config.lib.file.mkOutOfStoreSymlink "${dotfilesDir}/gtklock/layout.ui";
    "gtklock/style.css".source =
      config.lib.file.mkOutOfStoreSymlink "${dotfilesDir}/gtklock/style.css";
  };
}
