{
  services = {
    prometheus = {
      enable = true;
      port = 9001;
      globalConfig.scrape_interval = "15s";
    };

    nginx.virtualHosts."prometheus.yui.home" = {
      addSSL = true;
      sslCertificate = "/etc/nginx/ssl.cer";
      sslCertificateKey = "/etc/nginx/ssl.key";

      locations."/" = {
        proxyPass = "http://localhost:9001";
        proxyWebsockets = true;
      };
    };
  };
}
