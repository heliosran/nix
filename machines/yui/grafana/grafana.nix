{
  services = {
    grafana = {
      enable = true;

      settings = {
        server = {
          domain = "yui.home";
          http_port = 2342;
          root_url = "http://yui.home/";
        };

        "auth.anonymous" = {
          enabled = true;
          org_role = "Admin";
        };
        auth.disable_login_form = true;
      };
    };

    nginx = {
      upstreams.grafana = {
        servers."localhost:2342" = {};
        extraConfig = "keepalive 4;";
      };

      virtualHosts."yui.home" = {
        addSSL = true;
        sslCertificate = "/etc/nginx/ssl.cer";
        sslCertificateKey = "/etc/nginx/ssl.key";

        locations."/" = {
          proxyPass = "http://grafana";
          proxyWebsockets = true;
          extraConfig = ''
            proxy_http_version 1.1;
            proxy_set_header Connection "";
          '';
        };
      };
    };
  };
}
