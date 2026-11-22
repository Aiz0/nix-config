_: let
  skillSource = import ../../_lib.nix ./.;
in {
  flake.homeModules.aiz = {
    programs.albedo.skills."teach" = skillSource;
    programs.crush.skills."teach" = skillSource;
  };
}
