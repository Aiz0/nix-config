_: {
  flake.homeModules.aizDesktop = {
    osConfig,
    config,
    self,
    pkgs,
    ...
  }: {
    services.jellyfin-mpv-shim = {
      enable = true;
      mpvConfig = {
        vo = "gpu-next";
        screenshot-format = "png";
        screenshot-template = "%{media-title}-%wH.%wM.%wS.%wT-#%#00n";
        slang = "eng,en";
      };

      mpvBindings = {
        "MBTN_RIGHT" = "cycle pause";
        "shift+x" = "set sub-delay 0";

        # clipping (mpvcut.lua)
        "c" = "script-binding mpvcut/set-start";
        "v" = "script-binding mpvcut/set-end";
        "b" = "script-binding mpvcut/make-clip";
        "a" = "script-binding mpvcut/cycle-profile";
        "C" = "script-binding mpvcut/cancel";

        # bookmarks (jfbookmarks.lua)
        "n" = "script-binding jfbookmarks/add";
        "alt+n" = "script-binding jfbookmarks/next";
        "alt+p" = "script-binding jfbookmarks/prev";
        "N" = "script-binding jfbookmarks/menu";
      };

      settings = {
        # prefer web app
        start_minimized = true;
        fullscreen = true;
        # use uosc instead
        osc_style = "custom";
        # shim menu (mpv's mute key is unused)
        kb_menu = "m";
        lang = "eng";
        lang_filter_sub = true;
        screenshot_dir = "${config.xdg.userDirs.pictures}/screenshots";
        # set hostname explicitly so that it updates if hostname ever changes
        player_name = osConfig.networking.hostName;
        # Retry for 1 minute before showing window
        # should be good enough for most cases
        connect_retry_mins = 1;
        remote_kbps = 2147483;
      };
    };
    xdg.configFile = {
      jellyfin-mpv-shim-uosc = {
        source = "${self.inputs.mpv-uosc}/scripts/uosc";
        target = "jellyfin-mpv-shim/scripts/uosc";
        recursive = true;
      };
      jellyfin-mpv-shim-uosc-fonts = {
        source = "${self.inputs.mpv-uosc}/fonts";
        target = "jellyfin-mpv-shim/fonts";
        recursive = true;
      };
      jellyfin-mpv-shim-uosc-conf = {
        source = ./uosc.conf;
        target = "jellyfin-mpv-shim/script-opts/uosc.conf";
      };

      jellyfin-mpv-shim-scripts-mpvcut = {
        source = ./mpvcut.lua;
        target = "jellyfin-mpv-shim/scripts/mpvcut.lua";
      };
      jellyfin-mpv-shim-scripts-jfbookmarks = {
        source = ./jfbookmarks.lua;
        target = "jellyfin-mpv-shim/scripts/jfbookmarks.lua";
      };
      jellyfin-mpv-shim-mpvcut-conf = {
        text = ''
          save_directory=${config.xdg.userDirs.videos}/clips
          ffmpeg=${pkgs.ffmpeg}/bin/ffmpeg
          profiles=copy,mp4
          vaapi_device=/dev/dri/renderD128
          crf=20
          preset=medium
          qp=22
          audio_bitrate=192k
        '';
        target = "jellyfin-mpv-shim/script-opts/mpvcut.conf";
      };
      jellyfin-mpv-shim-jfbookmarks-conf = {
        text = ''
          store_file=${config.xdg.dataHome}/jellyfin-mpv-shim/bookmarks.json
        '';
        target = "jellyfin-mpv-shim/script-opts/jfbookmarks.conf";
      };
    };
  };
}
