_: let
  skillSource = import ../../_lib.nix ./.;
in {
  flake.homeModules.aizDesktop = {
    programs.albedo.skills."walkthrough-change" = skillSource;
    programs.crush.skills."walkthrough-change" = skillSource;
  };
}
