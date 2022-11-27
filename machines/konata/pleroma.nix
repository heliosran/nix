{
  age.secrets.pleroma = {
    file = ../../secrets/pleroma.age;
    owner = "pleroma";
  };

  services = {
    pleroma = {
      enable = true;
      configs = [(builtins.readFile ./pleroma.exs)];
      secretConfigFile = "/run/agenix/pleroma";
    };

    postgresql = {
      ensureDatabases = ["pleroma"];
      ensureUsers = [
        {
          name = "pleroma";
          # actually needs to be owner, update manually with `alter database`
          ensurePermissions."DATABASE pleroma" = "ALL PRIVILEGES";
        }
      ];
    };

    nginx.virtualHosts."toot.0upti.me" = {
      forceSSL = true;
      useACMEHost = "main";

      locations."/" = {
        proxyPass = "http://127.0.0.1:4000";
        recommendedProxySettings = true;

        extraConfig = ''
          client_max_body_size 16m;
        '';
      };
    };
  };
}
