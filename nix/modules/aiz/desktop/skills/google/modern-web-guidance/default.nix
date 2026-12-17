_: let
  skillSource = import ../../_lib.nix ./.;
in {
  flake.homeModules.aizDesktop = {
    programs.albedo.skills."modern-web-guidance" = skillSource;
    programs.crush.skills."modern-web-guidance" = skillSource;
  };
}
