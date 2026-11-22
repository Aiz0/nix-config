_: let
  skillSource = import ../../_lib.nix ./.;
in {
  flake.homeModules.aiz = {
    programs.albedo.skills."nix" = skillSource;
    programs.crush.skills."nix" = skillSource;
  };
}
