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
        recommendedProxySettings = false;

        extraConfig = ''
          etag on;
          gzip on;

          add_header 'Access-Control-Allow-Origin' '*' always;
          add_header 'Access-Control-Allow-Methods' 'POST, PUT, DELETE, GET, PATCH, OPTIONS' always;
          add_header 'Access-Control-Allow-Headers' 'Authorization, Content-Type, Idempotency-Key' always;
          add_header 'Access-Control-Expose-Headers' 'Link, X-RateLimit-Reset, X-RateLimit-Limit, X-RateLimit-Remaining, X-Request-Id' always;
          if ($request_method = OPTIONS) {
            return 204;
          }
          add_header X-XSS-Protection "1; mode=block";
          add_header X-Permitted-Cross-Domain-Policies none;
          add_header X-Frame-Options DENY;
          add_header X-Content-Type-Options nosniff;
          add_header Referrer-Policy same-origin;
          add_header X-Download-Options noopen;
          proxy_http_version 1.1;
          proxy_set_header Upgrade $http_upgrade;
          proxy_set_header Connection "upgrade";
          proxy_set_header Host $host;

          client_max_body_size 16m;
        '';
      };
    };
  };
}
