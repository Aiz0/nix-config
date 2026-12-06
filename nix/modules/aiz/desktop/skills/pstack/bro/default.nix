_: let
  skillSource = import ../../_lib.nix ./.;
in {
  flake.homeModules.aizDesktop = {
    programs.albedo.skills."bro" = skillSource;
    programs.crush.skills."bro" = skillSource;
  };
}
