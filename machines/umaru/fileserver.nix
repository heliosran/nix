{
  services.nginx.virtualHosts."static.0upti.me" = {
    forceSSL = true;
    useACMEHost = "main";

    root = "/srv/http";
    extraConfig = "autoindex on;";
  };
}
