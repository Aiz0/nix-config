{inputs, ...}: {
  flake.homeModules.aizDesktop = {
    imports = [inputs.albedo.homeModules.default];

    programs.albedo.enable = true;

    services.albedo = {
      enable = true;
      enableMcpIntegration = true;
      web.enable = true;

      settings = {
        config = {
          active = "hyper";

          providers.hyper = {
            extension = "openai";
            baseUrl = "https://hyper.charm.land/v1";
            protocol = "chat_completions";
            model = "deepseek-v4.1-flash-1017";
          };
        };
      };
    };
  };
}
