{ config, lib, pkgs, ... }:

let
  nvimConfigRoot = "${config.home.homeDirectory}/dotfiles/nvim-jetpack";
  nushellConfigFile = "${config.home.homeDirectory}/dotfiles/nushell/config.nu";
in
{
  home.packages = with pkgs; [
    # common tools
    wget
    unstable.fzf
    ripgrep
    tree
    jq

    # VCS
    git
    lazygit
    unstable.jujutsu
    actionlint

    # Editor
    vim
    neovim

    # CLI
    nnn
    starship
    glow

    unstable.mise
    p7zip

    # 処理系
    gcc
    python312
    nodejs_24
    gnumake
  ];

  home.sessionPath = [
    "${config.home.homeDirectory}/.local/bin"
  ];

  home.file = {
    ".config/nvim" = {
      force = true;
      source = config.lib.file.mkOutOfStoreSymlink nvimConfigRoot;
    };
    ".config/nushell/config.nu" = {
      force = true;
      source = config.lib.file.mkOutOfStoreSymlink nushellConfigFile;
    };
  };

  home.activation.relinkNvimConfig =
    lib.hm.dag.entryBetween [ "linkGeneration" ] [ "writeBoundary" ] ''
      nvimConfigTarget="$HOME/.config/nvim"
      if [[ -e "$nvimConfigTarget" || -L "$nvimConfigTarget" ]]; then
        run rm -rf "$nvimConfigTarget"
      fi
    '';

  programs.nushell.enable = true;
  programs.home-manager.enable = true;

  xdg.userDirs = {
    enable = true;
    createDirectories = true;

    documents = "${config.home.homeDirectory}/Documents";
    download = "${config.home.homeDirectory}/Downloads";
    music = "${config.home.homeDirectory}/Music";
    pictures = "${config.home.homeDirectory}/Pictures";
  };
}
