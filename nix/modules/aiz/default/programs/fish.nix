_: {
  flake.homeModules.aiz = {
    programs.fish = {
      enable = true;
      functions = {
        fish_greeting = "";
        fish_title = "";
      };
    };
    programs.man.generateCaches = false;
  };
}
