_: {
  flake.nixosModules.default = {
    boot.kernel.sysctl = {
      "vm.swappiness" = 100;
      "vm.page-cluster" = 3;
    };

    zramSwap = {
      enable = true;
      algorithm = "zstd";
      priority = 100;
      memoryMax = 8 * 1024 * 1024 * 1024;
    };
  };
}
