_: let
  skillSource = import ../../_lib.nix ./.;
in {
  flake.homeModules.aiz = {
    programs.crush.skills."technical-writing" = skillSource;
  };
}
