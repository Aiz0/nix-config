_: let
  skillSource = import ../../_lib.nix ./.;
in {
  flake.homeModules.aizDesktop = {
    programs.albedo.skills."how" = skillSource;
    programs.crush.skills."how" = skillSource;
  };
}
