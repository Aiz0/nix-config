_: let
  skillSource = import ../../_lib.nix ./.;
in {
  flake.homeModules.aiz = {
    programs.albedo.skills."unslop" = skillSource;
    programs.crush.skills."unslop" = skillSource;
  };
}
