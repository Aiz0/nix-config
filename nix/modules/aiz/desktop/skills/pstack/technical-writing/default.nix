_: let
  skillSource = import ../../_lib.nix ./.;
in {
  flake.homeModules.aizDesktop = {
    programs.albedo.skills."technical-writing" = skillSource;
    programs.crush.skills."technical-writing" = skillSource;
  };
}
