{
  services = {
    grafana = {
      enable = true;
      domain = "yui.home";
      port = 2342;
      addr = "127.0.0.1";
      rootUrl = "http://yui.home/";

      auth = {
        anonymous = {
          enable = true;
          org_role = "Admin";
        };
      };
    };

    grafana-image-renderer = {
      enable = true;
      provisionGrafana = true;
      settings.rendering.mode = "reusable";
    };

    nginx.virtualHosts."yui.home" = {
      addSSL = true;
      sslCertificate = "/etc/nginx/ssl.cer";
      sslCertificateKey = "/etc/nginx/ssl.key";

      locations."/" = {
        proxyPass = "http://localhost:2342";
        proxyWebsockets = true;
      };
    };
  };
}
