{pkgs, ...}: let
  packageFn = {
    buildGoModule,
    fetchFromGitHub,
  }:
    buildGoModule rec {
      pname = "sliding-sync-proxy";
      version = "0.99.1";

      src = fetchFromGitHub {
        owner = "matrix-org";
        repo = "sliding-sync";
        rev = "v${version}";
        hash = "sha256-g1yMGb8taToEFG6N057yPcdZB855r0f6EwnJ98FIiic=";
      };

      vendorHash = "sha256-FmibAVjKeJUrMSlhoE7onLoa4EVjQvjDI4oU4PB5LBE=";

      # Note: tests require a postgres install accessible to the current user
      doCheck = false;
    };
  package = pkgs.callPackage packageFn {};
in {
  services = {
    postgresql = {
      ensureDatabases = ["matrix-syncv3"];
      ensureUsers = [
        {
          name = "matrix-syncv3";
          ensurePermissions."DATABASE \"matrix-syncv3\"" = "ALL PRIVILEGES";
        }
      ];
    };

    nginx = {
      upstreams.syncv3 = {
        servers."127.0.0.1:8088" = {};
        extraConfig = "keepalive 16;";
      };

      virtualHosts = {
        "syncv3.matrix.0upti.me" = {
          forceSSL = true;
          useACMEHost = "main";
          kTLS = true;

          locations."/".proxyPass = "http://syncv3";
        };
      };
    };
  };

  systemd.services.matrix-syncv3 = {
    after = ["matrix-synapse.service" "postgresql.service"];
    wantedBy = ["multi-user.target"];
    serviceConfig = {
      DynamicUser = true;
      StateDirectory = "matrix-syncv3";
      WorkingDirectory = "/var/lib/matrix-syncv3";
      Environment = [
        "SYNCV3_SERVER=https://matrix.0upti.me"
        "SYNCV3_DB=postgresql:///matrix-syncv3?host=/run/postgresql"
        "SYNCV3_BINDADDR=127.0.0.1:8088"
      ];
    };
    script = ''
      path=/var/lib/matrix-syncv3/secret
      [ -f $path ] || ${pkgs.openssl}/bin/openssl rand -hex 32 > $path
      export SYNCV3_SECRET=$(cat $path)
      exec ${package}/bin/syncv3
    '';
  };
}
