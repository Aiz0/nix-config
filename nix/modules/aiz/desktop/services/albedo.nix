{inputs, ...}: {
  flake.homeModules.aizDesktop = {
    imports = [inputs.albedo.homeModules.default];

    programs.albedo.enable = true;

    services.albedo = {
      enable = true;
      enableMcpIntegration = true;
      web.enable = true;
    };
  };
}
