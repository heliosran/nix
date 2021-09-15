{
  services.grafana = {
    enable = true;
    domain = "yui.local";
    port = 2342;
    addr = "127.0.0.1";
  };

  services.nginx.virtualHosts."yui.local" = {
    locations."/" = {
      proxyPass = "http://localhost:2342";
      proxyWebsockets = true;
    };
  };
}
