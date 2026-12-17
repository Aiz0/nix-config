_: {
  flake.homeModules.niri = {
    config,
    lib,
    pkgs,
    self,
    ...
  }: let
    luciole = self.inputs.luciole.packages.${pkgs.stdenv.hostPlatform.system}.default;
    mediaPlayer = pkgs.mpv;
    editor = pkgs.zed-editor;
    imageViewer = pkgs.oculante;
    pdfViewer = pkgs.papers;
    terminal = pkgs.ghostty;
    terminalEditor = pkgs.helix;
    webBrowser = config.programs.zen-browser.finalPackage;
  in {
    home.sessionVariables = {
      BROWSER = baseNameOf (lib.getExe webBrowser);
      EDITOR = baseNameOf (lib.getExe terminalEditor);
      TERMINAL = baseNameOf (lib.getExe terminal);
    };

    xdg.mimeApps = {
      enable = true;

      # Extract each package's own MimeType associations in this priority order.
      defaultApplicationPackages = lib.unique [
        imageViewer
        pdfViewer
        webBrowser
        luciole
        mediaPlayer
        editor
      ];

      # Types the editor doesn't declare in its desktop file.
      defaultApplications = {
        "application/json" = ["dev.zed.Zed.desktop"];
        "application/x-shellscript" = ["dev.zed.Zed.desktop"];
        "text/markdown" = ["dev.zed.Zed.desktop"];
        "text/x-python" = ["dev.zed.Zed.desktop"];
      };
    };
  };
}
