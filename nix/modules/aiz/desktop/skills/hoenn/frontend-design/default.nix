_: let
  skillSource = import ../../_lib.nix ./.;
in {
  flake.homeModules.aizDesktop = {
    programs.albedo.skills."frontend-design" = skillSource;
    programs.crush.skills."frontend-design" = skillSource;
  };
}
