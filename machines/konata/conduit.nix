{
  inputs,
  pkgs,
  ...
}: {
  services = {
    matrix-conduit = {
      enable = true;
      package = inputs.conduit.packages.${pkgs.system}.default;
      settings.global = {
        address = "127.0.0.1";
        server_name = "0upti.me";
        database_backend = "rocksdb";
        allow_registration = false;
        url_preview_domain_contains_allowlist = ["*"];
        sentry = true;
        sentry_send_server_name = true;
        rocksdb_bottommost_compression = true;
      };
    };

    nginx = {
      upstreams.conduit = {
        servers."127.0.0.1:6167" = {};
        extraConfig = "keepalive 16;";
      };

      virtualHosts = {
        "matrix.0upti.me".locations."/" = {
          proxyPass = "http://conduit";
          extraConfig = ''
            proxy_hide_header Access-Control-Allow-Origin;
            add_header Access-Control-Allow-Origin *;
          '';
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
