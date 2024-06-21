{ pkgs, ... }:
{
  age.secrets.vaultwarden = {
    file = ../../secrets/vaultwarden.age;
    owner = "vaultwarden";
  };

  services = {
    vaultwarden = {
      enable = true;

      dbBackend = "postgresql";

      environmentFile = "/run/agenix/vaultwarden";

      config = {
        rocketAddress = "127.0.0.1";
        rocketPort = 8881;

        databaseUrl = "postgresql://vaultwarden@/vaultwarden";

        domain = "https://bw.0upti.me";
        signupsAllowed = false;

        pushEnabled = true;
      };

      # FIXME: workaround to make beta app work
      package = pkgs.vaultwarden-postgresql.overrideAttrs (_: rec {
        src = pkgs.fetchFromGitHub {
          owner = "dani-garcia";
          repo = "vaultwarden";
          rev = "remove_upcase";
          hash = "sha256-eebXz/Rtmjx5dqMJMAFO/yZ+9fwbH78yQ2thWETLizo=";
        };

        cargoDeps = pkgs.rustPlatform.importCargoLock {
          lockFile = "${src}/Cargo.lock";
          outputHashes."libmimalloc-sys-0.1.38" = "sha256-hDdhZDGD121WAZuyLfbP2I2TLAWo+InSy4NdfrMtH6I=";
        };
      });
    };

    postgresql = {
      ensureDatabases = [ "vaultwarden" ];
      ensureUsers = [
        {
          name = "vaultwarden";
          ensureDBOwnership = true;
        }
      ];
    };
    nginx = {
      upstreams.vaultwarden.servers."127.0.0.1:8881" = { };
      virtualHosts."bw.0upti.me".locations."/" = {
        proxyPass = "http://vaultwarden";
        proxyWebsockets = true;
      };
    };
  };

  # make sure we don't crash because postgres isn't ready
  systemd.services.vaultwarden.after = [ "postgresql.service" ];
}
