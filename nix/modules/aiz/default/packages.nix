{inputs, ...}: {
  flake.homeModules.aiz = {pkgs, ...}: {
    home.packages = with pkgs; [
      curl
      wget

      # github
      gh

      # tangled
      inputs.tg.packages.${pkgs.stdenv.hostPlatform.system}.tg

      # archives
      zip
      unzip

      # proton
      proton-drive-cli
      proton-pass-cli
    ];
  };
}
