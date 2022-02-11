{ pkgs, ... }:
{
  services.matrix-synapse = {
    enable = true;
    server_name = "0upti.me";

    # FIXME: horrifying hack
    package = pkgs.matrix-synapse.overrideAttrs (old: {
      preBuild = ''
        substituteInPlace synapse/python_dependencies.py \
          --replace "frozendict>=1,<2.1.2" "frozendict"
      '';
    });

    listeners = [
      {
        port = 8008;
        bind_address = "::1";
        type = "http";
        tls = false;
        x_forwarded = true;
        resources = [
          {
            names = [ "client" "federation" ];
            compress = false;
          }
        ];
      }
    ];

    url_preview_enabled = true;

    enable_metrics = true;
    verbose = "3";
  };

  services.postgresql = {
    # this actually needs to be created manually with the right collation settings...
    # CREATE DATABASE "matrix-synapse" TEMPLATE=template0 LC_COLLATE="C" LC_CTYPE="C";
    ensureDatabases = [ "matrix-synapse" ];
    ensureUsers = [
      {
        name = "matrix-synapse";
        ensurePermissions."DATABASE \"matrix-synapse\"" = "ALL PRIVILEGES";
      }
    ];
  };

  services.nginx.virtualHosts = {
    "0upti.me" = {
      locations."= /.well-known/matrix/server".extraConfig = ''
        add_header Content-Type application/json;
        add_header Access-Control-Allow-Origin *;
        return 200 '{"m.server": "matrix.0upti.me:443"}';
      '';
      locations."= /.well-known/matrix/client".extraConfig = ''
        add_header Content-Type application/json;
        add_header Access-Control-Allow-Origin *;
        return 200 '{"m.homeserver": {"base_url": "https://matrix.0upti.me/"}, "m.identity_server": {"base_url": "https://matrix.org/"}}';
      '';
    };

    "matrix.0upti.me" = {
      forceSSL = true;
      useACMEHost = "main";

      locations."/".proxyPass = "http://localhost:8008";
    };
  };
}
