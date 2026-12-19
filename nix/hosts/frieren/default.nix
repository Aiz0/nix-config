{
  inputs,
  self,
  ...
}: {
  config.flake.nixosConfigurations.frieren = inputs.nixpkgs.lib.nixosSystem {
    system = "x86_64-linux";
    modules = [
      inputs.determinate.nixosModules.default
      inputs.disko.nixosModules.disko
      self.nixosModules.niri
      inputs.sops-nix.nixosModules.sops
      self.nixosModules.default
      self.nixosModules.frieren
      self.nixosModules.desktop
      self.nixosModules.monoMic
      self.nixosModules.podman
      self.nixosModules.framework-laptop13
      self.nixosModules.framework-laptop13-amd-ai-300
      self.nixosModules.keyd-colemak
      self.nixosModules.aiz
      self.nixosModules.alloy
    ];
    specialArgs = {inherit self;};
  };
}
