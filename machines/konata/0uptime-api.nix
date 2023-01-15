{inputs, ...}: {
  imports = [inputs.zero-uptime-api.nixosModule];

  services = {
    zero-uptime-api = {
      enable = true;
      listenAddress = "0.0.0.0:8000";
    };

    nginx = {
      upstreams.api = {
        servers."http://localhost:8000" = {};
        extraConfig = "keepalive 16";
      };

      virtualHosts."api.0upti.me" = {
        forceSSL = true;
        useACMEHost = "main";

        locations."/" = {
          proxyPass = "http://api";
          extraConfig = ''
            proxy_http_version 1.1;
            proxy_set_header Connection "";
          '';
        };
      };
    };
  };
}
