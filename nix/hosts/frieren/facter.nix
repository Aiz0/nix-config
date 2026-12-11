_: {
  flake.nixosModules.frieren = {self, ...}: {
    hardware.facter.reportPath = self + "/nix/hosts/frieren/facter.json";
  };
}
