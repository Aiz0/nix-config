_: let
  skillSource = import ../../_lib.nix ./.;
in {
  flake.homeModules.aizDesktop = {
    programs.albedo.skills."gh-cli" = skillSource;
    programs.crush.skills."gh-cli" = skillSource;
  };
}
