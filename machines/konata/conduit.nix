{
  inputs,
  pkgs,
  ...
}: {
  containers.conduit2 = {
    autoStart = true;
    config = {
      services = {
        matrix-conduit = {
          enable = true;
          package = inputs.conduit.packages.${pkgs.system}.default;
          settings.global = {
            address = "127.0.0.1";
            port = 6168;
            server_name = "0upti.me";
            database_backend = "rocksdb";
            allow_registration = false;
          };
        };
      };
    };
  };

  services = {
    matrix-conduit = {
      enable = true;
      package = inputs.conduit.packages.${pkgs.system}.default;
      settings.global = {
        address = "127.0.0.1";
        server_name = "conduit.0upti.me";
        database_backend = "rocksdb";
        allow_registration = false;
      };
    };

    nginx = {
      upstreams.conduit = {
        servers."127.0.0.1:6167" = {};
        extraConfig = "keepalive 16;";
      };

      upstreams.conduit2 = {
        servers."127.0.0.1:6168" = {};
        extraConfig = "keepalive 16;";
      };

      virtualHosts = {
        "conduit.0upti.me" = {
          forceSSL = true;
          useACMEHost = "main";
          kTLS = true;

          locations = {
            "= /.well-known/matrix/server".extraConfig = ''
              add_header Content-Type application/json;
              add_header Access-Control-Allow-Origin *;
              return 200 '{"m.server": "conduit.0upti.me:443"}';
            '';
            "= /.well-known/matrix/client".extraConfig = ''
              add_header Content-Type application/json;
              add_header Access-Control-Allow-Origin *;
              return 200 '{"m.homeserver": {"base_url": "https://conduit.0upti.me/"}, "m.identity_server": {"base_url": "https://matrix.org/"}, "org.matrix.msc3575.proxy": {"url": "https://conduit.0upti.me"}}';
            '';
            "/".proxyPass = "http://conduit";
          };
        };

        "matrix.0upti.me" = {
          forceSSL = true;
          useACMEHost = "main";
          kTLS = true;

          locations."/".proxyPass = "http://conduit2";
        };

        "0upti.me".locations = {
          "= /.well-known/matrix/server".extraConfig = ''
            add_header Content-Type application/json;
            add_header Access-Control-Allow-Origin *;
            return 200 '{"m.server": "matrix.0upti.me:443"}';
          '';
          "= /.well-known/matrix/client".extraConfig = ''
            add_header Content-Type application/json;
            add_header Access-Control-Allow-Origin *;
            return 200 '{"m.homeserver": {"base_url": "https://matrix.0upti.me/"}, "m.identity_server": {"base_url": "https://matrix.org/"}, "org.matrix.msc3575.proxy": {"url": "https://matrix.0upti.me"}}';
          '';
        };
      };
    };
  };
}
