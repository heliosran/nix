{
  services.nginx.virtualHosts."static.0upti.me" = {
    forceSSL = true;
    useACMEHost = "main";
    http3 = true;
    kTLS = true;

    root = "/srv/http";
    extraConfig = "autoindex on;";
  };
}
