# config.nu
#
# Installed by:
# version = "0.104.0"
#
# This file is used to override default Nushell settings, define
# (or import) custom commands, or run any other startup tasks.
# See https://www.nushell.sh/book/configuration.html
#
# This file is loaded after env.nu and before login.nu
#
# You can open this file in your default editor using:
# config nu
#
# See `help config nu` for more options
#
# You can remove these comments if you want or leave
# them for future reference.

let local_bin = "~/.local/bin"
if ($local_bin | path exists) {
  $env.PATH = ($env.PATH | prepend $local_bin | uniq)
}

$env.config.show_banner = false
$env.config.buffer_editor = "nvim"

# aliases
alias lg = lazygit
alias "jj fetch" = jj git fetch
alias "jj push" = jj git push
alias "jj clone" = jj git clone
alias "jn" = jj new
alias "jst" = jj st
alias "jdesc" = jj desc -m
alias "jdiff" = jj diff

alias "winget upgrade all" = winget upgrade --all --silent --disable-interactivity --accept-package-agreements --accept-source-agreements

alias "niri-start" = exec niri-session

alias "unzip" = 7z x

# starship settings
mkdir ($nu.data-dir | path join "vendor/autoload")
starship init nu | save -f ($nu.data-dir | path join "vendor/autoload/starship.nu")

