_: {
  flake.nixosModules.miyabi = {
    config,
    lib,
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
            # k3s embedded etcd snapshots (created below) plus the cluster
            # identity files. etcd snapshots are encrypted with server/token,
            # so a restore needs the same token.
            "/var/lib/rancher/k3s/server/db/snapshots"
            "/var/lib/rancher/k3s/server/cred"
            "/var/lib/rancher/k3s/server/tls"
            "/var/lib/rancher/k3s/server/token"
          ]
          ++ config.myBackup.paths;
        exclude = [
          "**/*.log"
          "**/cache"
        ];
        # Take a fresh embedded etcd snapshot before each restic run and keep
        # the local snapshot directory small; restic archives the snapshots.
        backupPrepareCommand = ''
          ${config.services.k3s.package}/bin/k3s etcd-snapshot save &&
          ${config.services.k3s.package}/bin/k3s etcd-snapshot prune --snapshot-retention 5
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
