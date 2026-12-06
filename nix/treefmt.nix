_: {
  perSystem = _: {
    treefmt.config = {
      programs = {
        alejandra.enable = true;
        deadnix.enable = true;
        prettier.enable = true;
        shellcheck.enable = true;
        shfmt.enable = true;
        statix.enable = true;
      };
      settings.excludes = [
        "secrets/**"
        "k8s/secrets/**"
        "nix/modules/aiz/desktop/skills/google/**"
      ];
    };
  };
}
