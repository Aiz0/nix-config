_: let
  skillSource = import ../../_lib.nix ./.;
in {
  flake.homeModules.aizDesktop = {
    programs.albedo.skills."justifiable-tests" = skillSource;
    programs.crush.skills."justifiable-tests" = skillSource;
  };
}
