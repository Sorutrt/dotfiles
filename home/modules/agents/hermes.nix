{ config, inputs, lib, pkgs, ... }:

let
  hermesPackages = inputs.hermes-agent.packages.${pkgs.stdenv.hostPlatform.system};
  upstreamHermesPackage = hermesPackages.default;
  hermesPython = upstreamHermesPackage.passthru.hermesVenv;
  hermesNode = upstreamHermesPackage.passthru.hermesNpmLib.nodejs;
  hermesResources = "${upstreamHermesPackage}/share/hermes-agent";
  hermesRuntimePath = lib.makeBinPath ([
    hermesNode hermesPackages.pm-ripgrep hermesPackages.pm-ffmpeg pkgs.git pkgs.openssh
  ] ++ lib.optionals pkgs.stdenv.isLinux [ pkgs.wl-clipboard pkgs.xclip ]);
  # Project-specific controls belong to the project's independently pinned runtime.
  hermesPackage = pkgs.symlinkJoin {
    name = "hermes-agent-${upstreamHermesPackage.version}";
    paths = [ upstreamHermesPackage ];
    nativeBuildInputs = [ pkgs.makeWrapper ];
    postBuild = ''
      rm $out/bin/hermes
      makeWrapper ${hermesPython}/bin/python3 $out/bin/hermes \
        --add-flags ${./hermes-launch.py} \
        --set HERMES_BIN "$out/bin/hermes" \
        --set HERMES_PYTHON ${hermesPython}/bin/python3 \
        --set HERMES_NODE ${hermesNode}/bin/node \
        --set HERMES_INSTALL_ROOT ${hermesResources} \
        --set HERMES_BUNDLED_LOCALES ${hermesResources}/locales \
        --set HERMES_BUNDLED_PLUGINS ${hermesResources}/plugins \
        --set HERMES_BUNDLED_SKILLS ${hermesResources}/skills \
        --set HERMES_OPTIONAL_MCPS ${hermesResources}/optional-mcps \
        --set HERMES_OPTIONAL_SKILLS ${hermesResources}/optional-skills \
        --set HERMES_WEB_DIST ${hermesResources}/web_dist \
        --set HERMES_TUI_DIR ${upstreamHermesPackage}/ui-tui \
        --set HERMES_REVISION ${inputs.hermes-agent.rev or "unknown"} \
        --suffix PATH : ${hermesRuntimePath} \
        --run 'export HERMES_RUNTIME_DIR="''${HERMES_RUNTIME_DIR:-''${HERMES_HOME:-$HOME/.hermes}/tools}"'
    '';
  };
  sharedSkillRoot = "${config.home.homeDirectory}/dotfiles/agents/skills";
  sharedSkillSourceRoot = ../../../agents/skills;

  findSharedSkillDirs =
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
            ++ findSharedSkillDirs childRelativePath childPath
          else
            [ ])
        (builtins.readDir path)
    );

  hermesSkillFiles =
    lib.listToAttrs (
      map
        (relativePath: {
          name = ".hermes/skills/${relativePath}";
          value = {
            force = true;
            source = config.lib.file.mkOutOfStoreSymlink "${sharedSkillRoot}/${relativePath}";
          };
        })
        (findSharedSkillDirs "" sharedSkillSourceRoot)
    );
in
{
  home.packages = [
    hermesPackage
  ];

  home.file = hermesSkillFiles;
}
