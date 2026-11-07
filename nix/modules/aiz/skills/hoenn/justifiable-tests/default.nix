_: let
  skillSource = import ../../_lib.nix ./.;
in {
  flake.homeModules.aiz = {
    programs.crush.skills."justifiable-tests" = skillSource;
  };
}
