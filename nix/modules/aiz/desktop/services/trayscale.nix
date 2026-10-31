_: {
  flake.homeModules.aizDesktop = {
    # https://github.com/NixOS/nixpkgs/pull/576958
    services.trayscale.enable = false;
  };
}
