_: {
  flake.homeModules.aizDesktop = {
    self,
    config,
    lib,
    pkgs,
    ...
  }: let
    cfg = config.myHome.profiles.defaultApps;
    luciole = self.inputs.luciole.packages.${pkgs.stdenv.hostPlatform.system}.default;
  in {
    options.myHome.profiles.defaultApps = {
      audioPlayer = {
        package = lib.mkOption {
          type = lib.types.package;
          default = pkgs.mpv;
          description = "The default audio player package.";
        };

        exec = lib.mkOption {
          type = lib.types.str;
          default = lib.getExe cfg.audioPlayer.package;
          description = "The executable path for the default audio player.";
        };
      };

      editor = {
        package = lib.mkOption {
          type = lib.types.package;
          default = pkgs.zed-editor;
          description = "The default text editor package.";
        };

        exec = lib.mkOption {
          type = lib.types.str;
          default = lib.getExe cfg.editor.package;
          description = "The executable path for the default text editor.";
        };
      };

      fileManager = {
        package = lib.mkOption {
          type = lib.types.package;
          default = luciole;
          description = "The default file manager package.";
        };

        exec = lib.mkOption {
          type = lib.types.str;
          default = lib.getExe cfg.fileManager.package;
          description = "The executable path for the default file manager.";
        };
      };

      imageViewer = {
        package = lib.mkOption {
          type = lib.types.package;
          default = pkgs.oculante;
          description = "The default image viewer package.";
        };

        exec = lib.mkOption {
          type = lib.types.str;
          default = lib.getExe cfg.imageViewer.package;
          description = "The executable path for the default image viewer.";
        };
      };

      pdfViewer = {
        package = lib.mkOption {
          type = lib.types.package;
          default = pkgs.papers;
          description = "The default PDF viewer package.";
        };

        exec = lib.mkOption {
          type = lib.types.str;
          default = lib.getExe cfg.pdfViewer.package;
          description = "The executable path for the default PDF viewer.";
        };
      };

      terminal = {
        package = lib.mkOption {
          type = lib.types.package;
          default = pkgs.ghostty;
          description = "The default terminal emulator package.";
        };

        exec = lib.mkOption {
          type = lib.types.str;
          default = lib.getExe cfg.terminal.package;
          description = "The executable path for the default terminal emulator.";
        };
      };

      terminalEditor = {
        package = lib.mkOption {
          type = lib.types.package;
          default = pkgs.helix;
          description = "The default terminal text editor package.";
        };

        exec = lib.mkOption {
          type = lib.types.str;
          default = lib.getExe cfg.terminalEditor.package;
          description = "The executable path for the default terminal text editor.";
        };
      };

      videoPlayer = {
        package = lib.mkOption {
          type = lib.types.package;
          default = pkgs.mpv;
          description = "The default video player package.";
        };

        exec = lib.mkOption {
          type = lib.types.str;
          default = lib.getExe cfg.videoPlayer.package;
          description = "The executable path for the default video player.";
        };
      };

      webBrowser = {
        package = lib.mkOption {
          type = lib.types.package;
          default = config.programs.zen-browser.finalPackage;
          description = "The default web browser package.";
        };

        exec = lib.mkOption {
          type = lib.types.str;
          default = lib.getExe config.programs.zen-browser.finalPackage;
          description = "The executable path for the default web browser.";
        };
      };
    };

    config = {
      home = {
        packages = with cfg; [
          audioPlayer.package
          editor.package
          fileManager.package
          imageViewer.package
          pdfViewer.package
          terminal.package
          terminalEditor.package
          videoPlayer.package
          webBrowser.package
        ];

        sessionVariables = {
          BROWSER = "${builtins.baseNameOf cfg.webBrowser.exec}";
          EDITOR = "${builtins.baseNameOf cfg.terminalEditor.exec}";
          TERMINAL = "${builtins.baseNameOf cfg.terminal.exec}";
        };
      };

      xdg.mimeApps = {
        enable = true;

        # Extract each package's own MimeType associations in this priority order.
        defaultApplicationPackages = lib.unique (with cfg; [
          imageViewer.package
          pdfViewer.package
          webBrowser.package
          fileManager.package
          audioPlayer.package
          videoPlayer.package
          editor.package
        ]);

        # Types the editor doesn't declare in its desktop file.
        defaultApplications = {
          "application/json" = ["dev.zed.Zed.desktop"];
          "application/x-shellscript" = ["dev.zed.Zed.desktop"];
          "text/markdown" = ["dev.zed.Zed.desktop"];
          "text/x-python" = ["dev.zed.Zed.desktop"];
        };
      };
    };
  };
}
