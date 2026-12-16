_: {
  flake.homeModules.aiz = {pkgs, ...}: {
    home.packages = with pkgs; [
      curl
      wget

      # github
      gh

      # archives
      zip
      unzip

      # proton
      proton-drive-cli
      proton-pass-cli
    ];
  };
}
