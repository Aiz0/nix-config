_: {
  flake.nixosModules.miyabi = {
    config,
    lib,
    pkgs,
    self,
    ...
  }: {
    options.myBackup = {
      paths = lib.mkOption {
        type = lib.types.listOf lib.types.path;
        default = [];
        description = "Paths to include in the server backup";
      };
    };
    config = let
      localBackupPath = "/mnt/data/backups";
    in {
      sops.secrets.restic-password.sopsFile = self + "/secrets/restic-password.yaml";

      services.restic.backups.server-local = {
        initialize = true;
        repository = localBackupPath;
        passwordFile = config.sops.secrets.restic-password.path;
        paths =
          [
            "/etc/nixos"
            "/var/lib/nixos"
            # k3s SQLite state is not safe to copy while k3s holds it open;
            # backupPrepareCommand makes a consistent snapshot, and the
            # cluster identity files restore access to it.
            "/var/lib/rancher/k3s/server/backup/state.db"
            "/var/lib/rancher/k3s/server/cred"
            "/var/lib/rancher/k3s/server/tls"
            "/var/lib/rancher/k3s/server/token"
          ]
          ++ config.myBackup.paths;
        exclude = [
          "**/*.log"
          "**/cache"
        ];
        # To restore: stop k3s, replace server/db/state.db with the snapshot
        # (removing state.db-wal and state.db-shm), restore cred, tls, and
        # token, then start k3s.
        backupPrepareCommand = ''
          ${pkgs.coreutils}/bin/rm -rf /var/lib/rancher/k3s/server/backup
          ${pkgs.coreutils}/bin/install -d -m 0700 /var/lib/rancher/k3s/server/backup
          ${pkgs.sqlite}/bin/sqlite3 /var/lib/rancher/k3s/server/db/state.db \
            ".backup '/var/lib/rancher/k3s/server/backup/state.db'"
        '';
        backupCleanupCommand = ''
          ${pkgs.coreutils}/bin/rm -rf /var/lib/rancher/k3s/server/backup
        '';
        pruneOpts = [
          "--keep-daily 7"
          "--keep-weekly 4"
          "--keep-monthly 6"
        ];
        timerConfig = {
          OnCalendar = "daily";
          Persistent = true;
          RandomizedDelaySec = "3h";
        };
      };

      systemd.services.restic-backups-server-local.after = ["k3s.service"];
    };
  };
}
