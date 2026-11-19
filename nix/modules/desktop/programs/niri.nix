_: {
  flake.nixosModules.desktop = {pkgs, ...}: {
    # Fix for KDE apps not knowing what applications you have
    # https://github.com/NixOS/nixpkgs/issues/409986
    environment.etc."xdg/menus/applications.menu".source = "${pkgs.kdePackages.plasma-workspace}/etc/xdg/menus/plasma-applications.menu";

    environment.systemPackages = [
      pkgs.xwayland-satellite-unstable
    ];

    programs.niri = {
      enable = true;
      package = pkgs.niri-unstable;
    };
  };
}
