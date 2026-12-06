_: let
  skillSource = import ../../_lib.nix ./.;
in {
  flake.homeModules.aizDesktop = {
    programs.albedo.skills."why" = skillSource;
    programs.crush.skills."why" = skillSource;
  };
}
