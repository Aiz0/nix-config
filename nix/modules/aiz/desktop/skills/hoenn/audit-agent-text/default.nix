_: let
  skillSource = import ../../_lib.nix ./.;
in {
  flake.homeModules.aizDesktop = {
    programs.albedo.skills."audit-agent-text" = skillSource;
    programs.crush.skills."audit-agent-text" = skillSource;
  };
}
