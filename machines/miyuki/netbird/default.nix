{
  age.secrets = {
    "netbird/data-store-encryption-key".file = ./secrets/data-store-encryption-key.age;
    "netbird/turn-secret".file = ./secrets/turn-secret.age;
  };

  services = {
    netbird.server = {
      enable = true;
      enableNginx = true;
      domain = "nb.0upti.me";

      management = {
        metricsPort = 9190;
        turnDomain = "turn.0upti.me";
        dnsDomain = "nodes.nb.0upti.me";
        disableSingleAccountMode = true;
        oidcConfigEndpoint = "https://auth.0upti.me/oauth2/openid/netbird/.well-known/openid-configuration";

        settings = {
          DataStoreEncryptionKey._secret = "/run/agenix/netbird/data-store-encryption-key";
          TURNConfig = {
            Secret._secret = "/run/agenix/netbird/turn-secret";
            Turns = [
              {
                Proto = "udp";
                URI = "turn:turn.0upti.me:3478";
                Username = "";
                Password = null;
              }
              {
                Proto = "tcp";
                URI = "turn:turn.0upti.me:3478";
                Username = "";
                Password = null;
              }
            ];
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
}
