_: let
  skillSource = import ../../_lib.nix ./.;
in {
  flake.homeModules.aizDesktop = {
    programs.albedo.skills."modern-web-guidance" = skillSource;
  };
}
