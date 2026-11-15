_: {
  flake.nixosModules.default = {
    lib,
    self,
    ...
  }: {
    users.users.root.openssh.authorizedKeys.keyFiles = lib.pipe (builtins.readDir (self + "/keys")) [
      builtins.attrNames
      (lib.filter (file: lib.hasPrefix "aiz_" file && lib.hasSuffix ".pub" file))
      (lib.map (file: self + "/keys/${file}"))
    ];
  };
}
