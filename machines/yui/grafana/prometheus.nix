{
  services = {
    prometheus = {
      enable = true;
      port = 9001;
      globalConfig.scrape_interval = "15s";
    };

    nginx = {
      upstreams.prometheus = {
        servers."http://localhost:9001" = {};
        extraConfig = "keepalive 4";
      };
      virtualHosts."prometheus.yui.home" = {
        addSSL = true;
        sslCertificate = "/etc/nginx/ssl.cer";
        sslCertificateKey = "/etc/nginx/ssl.key";

        locations."/" = {
          proxyPass = "http://prometheus";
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
