{
  services.heisenbridge = {
    enable = true;
    homeserver = "https://matrix.0upti.me";
    owner = "@k900:0upti.me";
    identd.enable = true;
  };

  systemd.services.heisenbridge.after = [
    "continuwuity.service"
    "nginx.service"
  ];

  networking.firewall.allowedTCPPorts = [ 113 ];
}
