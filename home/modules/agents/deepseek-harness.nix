{ config, lib, ... }:

let
  repoRoot = ../../..;
  skillFiles = builtins.filter (path: baseNameOf path == "SKILL.md") (
    lib.filesystem.listFilesRecursive (repoRoot + "/agents/skills")
  );
  link = path: config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/${path}";
in
{
  home.file = lib.mkMerge ([
    { ".dsh/AGENTS.md".source = link "AGENTS.md"; }
  ] ++ map (path:
    let
      directory = dirOf (toString path);
      relativePath = lib.removePrefix "${toString repoRoot}/" directory;
    in
    { ".dsh/skills/${baseNameOf directory}".source = link relativePath; }
  ) skillFiles);
}
