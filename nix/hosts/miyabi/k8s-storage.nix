_:
# Host side of the Kubernetes workloads. The container definitions moved to
# k8s/, but directory ownership and permissions stay declarative here because
# pods mount these paths as hostPath and the containers run as fixed uids.
{
  flake.nixosModules.miyabi = _: let
    # soularr runs as slskd (see services/slskd.nix) and the shared media group.
    soularrUid = 981;
    mediaGid = 900;
  in {
    users = {
      users = {
        chaptarr = {
          group = "chaptarr";
          uid = 879;
        };
        bindery = {
          group = "bindery";
          uid = 872;
        };
        multi-scrobbler = {
          group = "multi-scrobbler";
          uid = 870;
        };
      };

      groups = {
        chaptarr = {gid = 879;};
        bindery = {gid = 872;};
        multi-scrobbler = {gid = 870;};
      };
    };

    systemd.tmpfiles.rules = [
      "d /var/lib/chaptarr 0755 chaptarr chaptarr"
      "d /mnt/data/downloads/chaptarr 0755 chaptarr chaptarr"
      "d /mnt/data/media/audiobooks/chaptarr 0755 chaptarr chaptarr"
      "d /mnt/data/media/ebooks/chaptarr 0755 chaptarr chaptarr"
      "d /var/lib/bindery 0755 bindery bindery"
      "d /mnt/data/downloads/bindery 0755 bindery bindery"
      "d /mnt/data/media/bindery 0755 bindery bindery"
      "d /var/lib/multi-scrobbler 0755 multi-scrobbler multi-scrobbler"
      "d /var/lib/soularr 0755 ${toString soularrUid} ${toString mediaGid}"
    ];

    myBackup.paths = [
      "/var/lib/chaptarr"
      "/var/lib/bindery"
      "/var/lib/multi-scrobbler"
      "/var/lib/soularr"
    ];
  };
}
