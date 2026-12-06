_: let
  skillSource = import ../../_lib.nix ./.;
in {
  flake.homeModules.aizDesktop = {
    programs.albedo.skills."nix" = skillSource;
    programs.crush.skills."nix" = skillSource;
  };
}
