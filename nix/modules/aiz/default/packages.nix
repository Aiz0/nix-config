_: {
  flake.homeModules.aiz = {pkgs, ...}: {
    home.packages = with pkgs; [
      curl
      wget

      # archives
      zip
      unzip

      # proton
      proton-drive-cli
      proton-pass-cli
    ];
  };
}
