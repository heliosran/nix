{
  services = {
    grafana = {
      enable = true;

      settings = {
        server = {
          domain = "yui.home";
          http_port = 2342;
          http_addr = "127.0.0.1";
          root_url = "http://yui.home/";
        };

        "auth.anonymous" = {
          enabled = true;
          org_role = "Admin";
        };
        auth.disable_login_form = true;
      };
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
