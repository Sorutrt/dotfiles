{ config, lib, pkgs, ... }:

let
  updateCodex = pkgs.writeShellApplication {
    name = "update-codex";
    runtimeInputs = [ pkgs.nodejs_24 ];
    text = ''
      export HOME="${config.home.homeDirectory}"
      export NPM_CONFIG_PREFIX="$HOME/.local"
      export PATH="$HOME/.local/bin:$PATH"

      mkdir -p "$HOME/.local"

      ${pkgs.nodejs_24}/bin/npm install -g npm@latest
      "$HOME/.local/bin/npm" install -g @openai/codex@latest
      npm --version
      codex --version
    '';
  };

  codexAgentsFile = "${config.home.homeDirectory}/dotfiles/codex/AGENTS.md";
  sharedSkillRoot = "${config.home.homeDirectory}/dotfiles/agents/skills";
  sharedSkillSourceRoot = ../../../agents/skills;

  findCodexSkillDirs =
    relativePath: path:
    lib.concatLists (
      lib.mapAttrsToList
        (name: type:
          let
            childRelativePath =
              if relativePath == "" then name else "${relativePath}/${name}";
            childPath = path + "/${name}";
          in
          if type == "directory" then
            (lib.optional (builtins.pathExists (childPath + "/SKILL.md")) childRelativePath)
            ++ findCodexSkillDirs childRelativePath childPath
          else
            [ ])
        (builtins.readDir path)
    );

  codexSkillDirs = findCodexSkillDirs "" sharedSkillSourceRoot;

  codexSkillFiles =
    lib.listToAttrs (
      map
        (relativePath: {
          name = ".codex/skills/${relativePath}";
          value = {
            force = true;
            source = config.lib.file.mkOutOfStoreSymlink "${sharedSkillRoot}/${relativePath}";
          };
        })
        codexSkillDirs
    );
in
{
  home.packages = with pkgs; [
    # AI
    # pkgs.codex is old. Use update-codex to install the latest release on demand.
    bubblewrap
    tokf
    updateCodex
  ];

  home.file =
    {
      ".codex/AGENTS.md" = {
        force = true;
        source = config.lib.file.mkOutOfStoreSymlink codexAgentsFile;
      };
    }
    // codexSkillFiles;

  home.activation.installTokfCodexHook =
    lib.hm.dag.entryAfter [ "writeBoundary" ] ''
      run ${pkgs.tokf}/bin/tokf hook install --global --tool codex
    '';
}
