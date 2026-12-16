_: let
  skillSource = import ../../_lib.nix ./.;
in {
  flake.homeModules.aizDesktop = {
    programs.albedo.skills."algo-qa" = skillSource;
    programs.crush.skills."algo-qa" = skillSource;
  };
}
