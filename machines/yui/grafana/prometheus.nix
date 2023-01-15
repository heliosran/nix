{
  services = {
    prometheus = {
      enable = true;
      listenAddress = "127.0.0.1";
      port = 9001;
      globalConfig.scrape_interval = "15s";
    };

    nginx = {
      upstreams.prometheus = {
        servers."127.0.0.1:9001" = {};
        extraConfig = "keepalive 4;";
      };
      virtualHosts."prometheus.yui.home" = {
        addSSL = true;
        sslCertificate = "/etc/nginx/ssl.cer";
        sslCertificateKey = "/etc/nginx/ssl.key";

        locations."/" = {
          proxyPass = "http://prometheus";
          proxyWebsockets = true;
          extraConfig = ''
            proxy_set_header Connection "";
          '';
        };
      };
    };
  };
}
