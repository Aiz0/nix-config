_: let
  skillSource = import ../../_lib.nix ./.;
in {
  flake.homeModules.aizDesktop = {
    programs.albedo.skills."maintainable-python" = skillSource;
    programs.crush.skills."maintainable-python" = skillSource;
  };
}
