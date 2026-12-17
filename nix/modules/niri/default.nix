_: {
  flake = {
    nixosModules.niri = {
      pkgs,
      self,
      ...
    }: {
      # Fix for KDE apps not knowing what applications you have
      # https://github.com/NixOS/nixpkgs/issues/409986
      environment.etc."xdg/menus/applications.menu".source = "${pkgs.kdePackages.plasma-workspace}/etc/xdg/menus/plasma-applications.menu";

      environment.systemPackages = [
        pkgs.brightnessctl
        pkgs.xwayland-satellite-unstable
      ];

      programs.niri = {
        enable = true;
        package = self.packages.${pkgs.stdenv.hostPlatform.system}.niri;
        useNautilus = false;
      };
    };

    homeModules.niri = {
      pkgs,
      self,
      ...
    }: {
      services = {
        gnome-keyring.enable = true;
        polkit-gnome.enable = true;
      };

      xdg.portal = {
        enable = true;
        config = let
          preferred = {
            default = ["gtk" "gnome"];
            "org.freedesktop.impl.portal.Settings" = "gtk";
            "org.freedesktop.impl.portal.FileChooser" = ["luciole" "gtk"];
          };
        in {
          common = preferred;
          niri = preferred;
        };
        extraPortals = [
          self.inputs.luciole.packages.${pkgs.stdenv.hostPlatform.system}.default
          pkgs.xdg-desktop-portal-gtk
          pkgs.xdg-desktop-portal-gnome
        ];
      };

      wayland.windowManager.niri = {
        enable = true;
        package = self.packages.${pkgs.stdenv.hostPlatform.system}.niri;
        portalPackage = null;
        xwaylandSatellitePackage = null;
      };
    };
  };
}
