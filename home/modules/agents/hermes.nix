{ config, inputs, lib, pkgs, ... }:

let
  upstreamHermesPackage = inputs.hermes-agent.packages.${pkgs.stdenv.hostPlatform.system}.default;
  upstreamHermesSitePackages =
    "${upstreamHermesPackage.passthru.hermesVenv}/${upstreamHermesPackage.passthru.python.sitePackages}";
  patchedHermesAgentModules = pkgs.runCommand "hermes-kanban-control-modules" {
    nativeBuildInputs = [ pkgs.patch ];
  } ''
    mkdir -p $out
    cp -rL ${upstreamHermesSitePackages}/agent $out/agent
    cp -rL ${upstreamHermesSitePackages}/hermes_cli $out/hermes_cli
    cp -rL ${upstreamHermesSitePackages}/tools $out/tools
    cp -L ${upstreamHermesSitePackages}/cli.py $out/cli.py
    cp -L ${upstreamHermesSitePackages}/hermes_bootstrap.py $out/hermes_bootstrap.py
    chmod -R u+w $out
    patch -p1 -d $out < ${./patches/hermes-kanban-decompose-sticky-triage.patch}
    patch -p1 -d $out < ${./patches/hermes-review-cost-controls.patch}
    patch -p1 -d $out < ${./patches/hermes-nix-launcher-root.patch}
  '';
  hermesPackage = pkgs.symlinkJoin {
    name = "hermes-agent-patched-${upstreamHermesPackage.version}";
    paths = [ upstreamHermesPackage ];
    nativeBuildInputs = [ pkgs.makeWrapper ];
    postBuild = ''
      rm $out/bin/hermes
      makeWrapper ${upstreamHermesPackage}/bin/hermes $out/bin/hermes \
        --prefix PYTHONPATH : ${patchedHermesAgentModules} \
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
