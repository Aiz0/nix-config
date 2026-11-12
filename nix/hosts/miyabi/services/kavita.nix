_: {
  flake.nixosModules.miyabi = {
    config,
    self,
    ...
  }: {
    sops.secrets.kavita-token-key.sopsFile = self + "/secrets/kavita.yaml";
    services.kavita = {
      enable = true;
      dataDir = "/var/lib/kavita";
      settings.TokenKey = "@token_key@";
      credentials.token_key = config.sops.secrets.kavita-token-key.path;
    };
    myBackup.paths = [
      "${config.services.kavita.dataDir}/config/backups"
    ];
  };
}
