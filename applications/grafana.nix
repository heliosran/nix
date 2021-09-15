{
  services.grafana = {
    enable = true;
    domain = "yui.local";
    port = 2342;
    addr = "127.0.0.1";

    auth = {
      anonymous = {
        enable = true;
        org_role = "Admin";
      };
    };
  };

  services.nginx.virtualHosts."yui.local" = {
    locations."/" = {
      proxyPass = "http://localhost:2342";
      proxyWebsockets = true;
    };
  };
}
