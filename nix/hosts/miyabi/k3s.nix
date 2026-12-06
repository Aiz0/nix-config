_:
# k3s for the workloads that used to be Podman OCI containers.
{
  flake.nixosModules.miyabi = {
    services.k3s = {
      enable = true;
      role = "server";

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
