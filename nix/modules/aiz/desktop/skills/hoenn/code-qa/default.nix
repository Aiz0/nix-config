_: let
  skillSource = import ../../_lib.nix ./.;
in {
  flake.homeModules.aizDesktop = {
    programs.albedo.skills."code-qa" = skillSource;
    programs.crush.skills."code-qa" = skillSource;
  };
}
