_:
# k3s for the workloads that used to be Podman OCI containers.
{
  flake.nixosModules.miyabi = {
    services.k3s = {
      enable = true;
      role = "server";
      # Single-node embedded etcd instead of the default SQLite datastore so
      # k3s can take consistent etcd snapshots for backups and the cluster can
      # grow past one server later. On an existing SQLite cluster k3s migrates
      # the data automatically when it starts with --cluster-init.
      clusterInit = true;

      # Caddy keeps 80/443 for the tailnet hostnames.
      disable = ["traefik" "servicelb"];

      extraFlags = [
        "--kube-controller-manager-arg=terminated-pod-gc-threshold=10"
      ];

      gracefulNodeShutdown = {
        enable = true;
        shutdownGracePeriod = "45s";
        shutdownGracePeriodCriticalPods = "10s";
      };
    };
  };
}
