_: let
  skillSource = import ../../_lib.nix ./.;
in {
  flake.homeModules.aizDesktop = {
    programs.albedo.skills."quality-code" = skillSource;
    programs.crush.skills."quality-code" = skillSource;
  };
}
