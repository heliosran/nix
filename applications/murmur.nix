{ config, pkgs, ... }:

let
  certsDirectory = config.security.acme.certs.main.directory;
in
{
  nixpkgs.config.packageOverrides = pkgs: {
      # workaround https://github.com/NixOS/nixpkgs/issues/98581
      murmur = pkgs.murmur.override { iceSupport = false; };
  };

  services.murmur = {
    enable = true;

    registerName = "0upti.me";
    welcometext = "<br />Welcome to the <b>0upti.me</b> Mumble server.<br />Poke @K900 if shit goes wrong.<br />";

    bandwidth = 200000;
    users = 100;

    sslCert = "${certsDirectory}/fullchain.pem";
    sslKey = "${certsDirectory}/key.pem";

    extraConfig = "grpc = localhost:50051";
  };

  # allow Murmur to access our certs
  systemd.services.murmur.serviceConfig.Group = "acme";

  networking.firewall = {
    allowedTCPPorts = [64738];
    allowedUDPPorts = [64738];
  };

  # add redirect page to Nginx
  services.nginx.virtualHosts."mumble.0upti.me" = {
    forceSSL = true;
    useACMEHost = "main";

    locations = {
      "/" = {
        return = "301 mumble://0upti.me$request_uri";
      };
    };
  };
}
