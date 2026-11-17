{
  inputs,
  self,
  ...
}: {
  config.flake.nixosConfigurations.miyabi = inputs.nixpkgs.lib.nixosSystem {
    system = "x86_64-linux";
    modules = [
      inputs.determinate.nixosModules.default
      self.nixosModules.default
      inputs.disko.nixosModules.disko
      inputs.sops-nix.nixosModules.sops
      self.nixosModules.miyabi
      self.nixosModules.prometheusNode
      self.nixosModules.qbittorrent
      self.nixosModules.amd-cpu
      self.nixosModules.nvidia-gpu
      self.nixosModules.aiz
    ];
    specialArgs = {inherit self;};
  };
}
