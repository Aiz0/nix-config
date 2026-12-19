_: {
  flake.nixosModules.alloy = {config, ...}: {
    services.alloy = {
      enable = true;
      extraFlags = ["--storage.path=/var/lib/alloy/data-alloy" "--disable-reporting"];
    };

    environment.etc."alloy/config.alloy".text = ''
      loki.write "default" {
        endpoint {
          url = "http://miyabi:3030/loki/api/v1/push"
          remote_timeout = "10s"
          min_backoff_period = "500ms"
          max_backoff_period = "5m"
          max_backoff_retries = 20
          retry_on_http_429 = true
        }
      }

      loki.process "redact" {
        forward_to = [loki.write.default.receiver]
        stage.replace {
          expression = `(?i)\b(?:x-plex-token|plexonlinetoken|access_token|refresh_token|api[_-]?key|password|client_secret|authorization)["' ]*(?:[:=]|%3[dDaA])\s*"((?:\\.|[^"\\])*)"`
          replace = "[REDACTED]"
        }
        stage.replace {
          expression = `(?i)\b(?:x-plex-token|plexonlinetoken|access_token|refresh_token|api[_-]?key|password|client_secret|authorization)["' ]*(?:[:=]|%3[dDaA])\s*'((?:\\.|[^'\\])*)'`
          replace = "[REDACTED]"
        }
        stage.replace {
          expression = `(?i)\b(?:x-plex-token|plexonlinetoken|access_token|refresh_token|api[_-]?key|password|client_secret|authorization)["' ]*(?:[:=]|%3[dDaA])\s*(?:bearer\s+|basic\s+)?([^&\s"'<>]+)`
          replace = "[REDACTED]"
        }
      }

      loki.relabel "journal" {
        forward_to = []

        rule {
          source_labels = ["__journal__systemd_unit"]
          target_label  = "unit"
        }

        rule {
          source_labels = ["__journal__systemd_unit"]
          regex         = "^([^.]+)[.]service$"
          target_label  = "service"
          replacement   = "$1"
        }

        rule {
          source_labels = ["__journal__systemd_user_unit"]
          target_label  = "user_unit"
        }

        rule {
          source_labels = ["__journal_priority_keyword"]
          target_label  = "level"
        }
      }

      loki.source.journal "read" {
        forward_to    = [loki.process.redact.receiver]
        relabel_rules = loki.relabel.journal.rules
        max_age       = "720h"
        labels        = {
          job     = "systemd-journal",
          host    = "${config.networking.hostName}",
          node    = "${config.networking.hostName}",
          cluster = "miku-climb",
          os      = "linux",
        }
      }
    '';
  };
}
