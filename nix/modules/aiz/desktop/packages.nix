{inputs, ...}: {
  flake.homeModules.aizDesktop = {pkgs, ...}: {
    # TODO: think about if certain stuff should be in separate modules
    home.packages = with pkgs; [
      wl-clipboard-rs

      kdePackages.ark
      kdePackages.kservice
      kdePackages.qtsvg

      seahorse

      spotify
      freetube
      nur.repos.Ev357.helium
      obsidian

      # image, video, audio editing
      krita
      overmix
      video-trimmer
      # https://github.com/NixOS/nixpkgs/issues/572942
      # audacity
      ffmpeg
      imagemagick

      # chat
      inputs.colibri.packages.${pkgs.stdenv.hostPlatform.system}.default
      element-desktop
      signal-desktop

      # games
      prismlauncher # minecraft-launcher
      osu-lazer-bin
      bottles
      protonplus
      r2modman
      gale

      # Dev
      nodejs
      deno
      pnpm
      pakku
    ];
  };
}
