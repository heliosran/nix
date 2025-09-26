{ inputs, pkgs, ... }:
{
  age.secrets.transmission = {
    file = ../../../secrets/transmission.age;
    owner = "nginx";
  };

  services = {
    transmission = {
      enable = true;
      package = pkgs.transmission_4;

      user = "media";

      openPeerPorts = true;
      openRPCPort = false;

      webHome = pkgs.trgui-ng-web;

      settings = {
        download-dir = "/media/Torrents";
        incomplete-dir-enabled = false;

        rpc-bind-address = "0.0.0.0";
        rpc-port = 8081;

        rpc-authentication-required = false;

        rpc-host-whitelist-enabled = false;
        rpc-whitelist-enabled = false;

        default-trackers = builtins.readFile "${inputs.trackerlist}/trackers_all.txt";
      };
    };
  };

  systemd.services.transmission.serviceConfig.LimitNOFILE = 524288;

  services.nginx = {
    upstreams.transmission.servers."127.0.0.1:8081" = { };

    virtualHosts."bt.ts.0upti.me".locations."/" = {
      proxyPass = "http://transmission";
      proxyWebsockets = true;

      extraConfig = ''
        satisfy any;
        auth_basic "Fallback auth";
        auth_basic_user_file /run/agenix/transmission;
      '';
    };
  };

  networking.firewall.interfaces.tailscale0.allowedTCPPorts = [ 8081 ];
}
