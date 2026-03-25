{
  age.secrets = {
    "netbird/data-store-encryption-key".file = ./secrets/data-store-encryption-key.age;
    "netbird/relay-secret".file = ./secrets/relay-secret.age;
    "netbird/turn-password".file = ./secrets/turn-password.age;
  };

  services = {
    netbird.server = {
      enable = true;
      enableNginx = true;
      domain = "nb.0upti.me";

      management = {
        metricsPort = 9190;
        turnDomain = "not-real.0upti.me";
        dnsDomain = "nodes.nb.0upti.me";
        oidcConfigEndpoint = "https://auth.0upti.me/oauth2/openid/netbird/.well-known/openid-configuration";

        settings = {
          DataStoreEncryptionKey._secret = "/run/agenix/netbird/data-store-encryption-key";
          Stuns =
            let
              mkServer = host: {
                Proto = "udp";
                URI = "stun:${host}:3478";
                Username = "netbird";
                Password._secret = "/run/agenix/netbird/turn-password";
              };
            in
            map mkServer [
              "konata.r.0upti.me"
              "miyuki.r.0upti.me"
            ];
          TURNConfig = {
            Secret._secret = "/run/agenix/netbird/relay-secret";
            Turns =
              let
                mkServer = host: {
                  Proto = "udp";
                  URI = "turn:${host}:3478";
                  Username = "netbird";
                  Password._secret = "/run/agenix/netbird/turn-password";
                };
              in
              map mkServer [
                "konata.r.0upti.me"
                "miyuki.r.0upti.me"
              ];
            CredentialsTTL = "12h";
          };
          Relay = {
            Addresses = [
              "rels://konata.r.0upti.me:4443"
              "rels://miyuki.r.0upti.me:4443"
            ];
            Secret._secret = "/run/agenix/netbird/relay-secret";
            CredentialsTTL = "12h";
          };
          StoreConfig.Engine = "postgres";
          DeviceAuthorizationFlow.ProviderConfig.Scope = "openid profile email groups";
          PKCEAuthorizationFlow.ProviderConfig.Scope = "openid profile email groups";
        };
      };

      signal.metricsPort = 9191;

      dashboard.settings = {
        AUTH_AUTHORITY = "https://auth.0upti.me/oauth2/openid/netbird/";
        AUTH_REDIRECT_URI = "/oauth2/callback";
        AUTH_SILENT_REDIRECT_URI = "/oauth2/callback/silent";
        AUTH_SUPPORTED_SCOPES = "openid profile email groups";
      };
    };

    postgresql = {
      authentication = "local netbird netbird peer map=allow-root-netbird";
      identMap = "allow-root-netbird root netbird";

      ensureDatabases = [ "netbird" ];
      ensureUsers = [
        {
          name = "netbird";
          ensureDBOwnership = true;
        }
      ];
    };
  };

  systemd.services.netbird-management.environment.NETBIRD_STORE_ENGINE_POSTGRES_DSN =
    "postgres:///netbird?user=netbird&host=/run/postgresql";

  environment.etc."alloy/netbird.alloy".text = ''
    scrape_local "netbird_management" {
      name = "netbird-management"
      port = 9190
    }

    scrape_local "netbird_signal" {
      name = "netbird-signal"
      port = 9191
    }
  '';
}
