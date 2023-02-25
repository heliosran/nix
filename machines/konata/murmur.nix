{
  config,
  lib,
  ...
}: let
  certsDirectory = config.security.acme.certs.main.directory;
in {
  services = {
    murmur = {
      enable = true;

      registerName = "0upti.me";
      welcometext = "<br />Welcome to the <b>0upti.me</b> Mumble server.<br />Poke @K900 if shit goes wrong.<br />";

      bandwidth = 200000;
      users = 100;

      sslCert = "${certsDirectory}/fullchain.pem";
      sslKey = "${certsDirectory}/key.pem";

      extraConfig = "grpc = 127.0.0.1:50051";
    };

    # add redirect page to Nginx
    nginx.virtualHosts."mumble.0upti.me" = {
      forceSSL = true;
      useACMEHost = "main";
      kTLS = true;

      locations."/".return = "301 mumble://0upti.me$request_uri";
    };
  };

  # allow Murmur to access our certs
  systemd.services.murmur = {
    after = ["acme-main.service"];
    serviceConfig.Group = lib.mkForce "acme";
  };

  networking.firewall = {
    allowedTCPPorts = [64738];
    allowedUDPPorts = [64738];
  };
}
