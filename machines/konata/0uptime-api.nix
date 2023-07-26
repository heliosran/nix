{inputs, ...}: {
  imports = [inputs.zero-uptime-api.nixosModules.default];

  services = {
    zero-uptime-api = {
      enable = true;
      listenAddress = "127.0.0.1:8000";
    };

    zero-uptime-exporter = {
      enable = true;
      listenAddress = "0.0.0.0:9005";
      databaseUrl = "postgres:///chinatsu?user=chinatsu&host=/run/postgresql";
    };

    nginx = {
      upstreams.api = {
        servers."127.0.0.1:8000" = {};
        extraConfig = "keepalive 16;";
      };

      virtualHosts."api.0upti.me" = {
        forceSSL = true;
        useACMEHost = "main";

        locations."/".proxyPass = "http://api";

        extraConfig = ''
          proxy_buffer_size 256k;
          proxy_buffers 8 256k;
        '';
      };
    };
  };

  networking.firewall.interfaces.tailscale0.allowedTCPPorts = [9005];
}
