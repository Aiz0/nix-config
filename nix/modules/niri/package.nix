{
  inputs,
  lib,
  ...
}: {
  perSystem = {pkgs, ...}: {
    packages = lib.optionalAttrs pkgs.stdenv.hostPlatform.isLinux (let
      niriConfig = pkgs.writeText "niri-config.kdl" (builtins.readFile ./config.kdl);
      # Niri expands `~` in includes but not environment variables; this matches
      # XDG_CONFIG_HOME in nix/modules/default/xdg.nix.
      configHome = "~/local/config";
    in {
      niri = inputs.nix-wrapper-modules.wrappers.niri.wrap {
        inherit pkgs;
        package = pkgs.niri-unstable;

        "config.kdl".content = ''
          include "${niriConfig}"
          include optional=true "${configHome}/niri/monitors.kdl"
          include optional=true "${configHome}/niri/config.kdl"
        '';
      };
    });
  };
}
