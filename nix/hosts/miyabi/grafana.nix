_: {
  flake.nixosModules.miyabi = {
    config,
    self,
    ...
  }: {
    sops.secrets.grafana-secret-key = {
      sopsFile = self + "/secrets/grafana.yaml";
      owner = "grafana";
      group = "grafana";
    };
    services = {
      grafana = {
        enable = true;

        settings = {
          security.secret_key = "$__file{${config.sops.secrets.grafana-secret-key.path}}";
          server = {
            http_addr = "0.0.0.0";
            http_port = config.mySnippets.tailnet.networkMap.grafana.port;
            domain = config.mySnippets.tailnet.networkMap.grafana.vHost;
          };
        };

        provision = {
          enable = true;

          datasources.settings.datasources = [
            {
              name = "Prometheus";
              type = "prometheus";
              access = "proxy";
              url = "https://${config.mySnippets.tailnet.networkMap.prometheus.vHost}";
            }
            {
              name = "Loki";
              type = "loki";
              access = "proxy";
              url = "https://${config.mySnippets.tailnet.networkMap.loki.vHost}";
            }
          ];
        };
      };

      loki = {
        enable = true;
        dataDir = "/var/lib/loki";

        configuration = {
          auth_enabled = false;

          server = {
            http_listen_port = config.mySnippets.tailnet.networkMap.loki.port;
            grpc_listen_port = 0;
          };

          common = {
            path_prefix = "/var/lib/loki";
            replication_factor = 1;

            storage.filesystem = {
              chunks_directory = "/var/lib/loki/chunks";
              rules_directory = "/var/lib/loki/rules";
            };

            ring.kvstore.store = "inmemory";
          };

          compactor = {
            working_directory = "/var/lib/loki/compactor";
            retention_enabled = true;
            delete_request_store = "filesystem";
          };

          limits_config = {
            retention_period = "30d";
            reject_old_samples_max_age = "720h";
            volume_enabled = true;
          };

          schema_config.configs = [
            {
              from = "2026-01-01";
              store = "tsdb";
              object_store = "filesystem";
              schema = "v13";
              index = {
                prefix = "index_";
                period = "24h";
              };
            }
          ];

          analytics.reporting_enabled = false;
        };
      };

      prometheus = {
        enable = true;
        globalConfig.scrape_interval = "10s";
        inherit (config.mySnippets.tailnet.networkMap.prometheus) port;

        scrapeConfigs = [
          {
            job_name = "loki";
            static_configs = [
              {
                targets = ["127.0.0.1:3030"];
                labels.instance = "miyabi";
              }
            ];
          }

          {
            job_name = "bazarr";
            static_configs = [
              {
                targets = ["miyabi:9708"];
              }
            ];
          }

          {
            job_name = "lidarr";
            static_configs = [
              {
                targets = ["miyabi:9709"];
              }
            ];
          }

          {
            job_name = "prowlarr";
            static_configs = [
              {
                targets = ["miyabi:9710"];
              }
            ];
          }

          {
            job_name = "radarr";
            static_configs = [
              {
                targets = ["miyabi:9711"];
              }
            ];
          }

          {
            job_name = "smartctl";
            static_configs = [
              {
                targets = ["miyabi:9633"];
                labels.instance = "miyabi";
              }
            ];
          }

          {
            job_name = "sonarr";
            static_configs = [
              {
                targets = ["miyabi:9712"];
              }
            ];
          }

          {
            job_name = "node";
            static_configs = [
              {
                targets = ["miyabi:3021"];
                labels.instance = "miyabi";
              }
              {
                targets = ["sakurasou:3021"];
                labels.instance = "sakurasou";
              }
              {
                targets = ["holo:3021"];
                labels.instance = "holo";
              }
            ];
          }
        ];
      };
    };
  };
}
