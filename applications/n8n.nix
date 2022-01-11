{
  nixpkgs.overlays = [
    (final: prev: { n8n = prev.callPackage ../backports/n8n/default.nix { }; })
  ];

  services.n8n = {
    enable = true;
    settings = {
      host = "n8n.yui.home";
      port = "5678";
      generic.timezone = "Europe/Moscow";
    };
  };

  systemd.services.n8n.environment.HOME = "/var/lib/n8n";

  services.nginx.virtualHosts."n8n.yui.home" = {
    addSSL = true;
    sslCertificate = "/etc/nginx/ssl.cer";
    sslCertificateKey = "/etc/nginx/ssl.key";

    locations."/" = {
      proxyPass = "http://localhost:5678";
      proxyWebsockets = true;
    };
  };

  services.prometheus.scrapeConfigs = [
    {
      job_name = "n8n";
      static_configs = [{
        targets = [ "localhost:5678" ];
      }];
    }
  ];
}
