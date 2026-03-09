{ lib, ... }:
{
  options.services.nginx.virtualHosts = lib.mkOption {
    type = lib.types.attrsOf (
      lib.types.submodule {
        # Priority higher than local defaults
        config = lib.mkOverride 98 {
          listen = [ { addr = "unix:/run/nginx/nginx.sock"; } ];
        };
      }
    );
  };

  config.services.nginx.streamConfig = ''
    upstream telemt {
      server 127.0.0.1:3333;
    }
    upstream http {
      server unix:/run/nginx/nginx.sock;
    }

    map $ssl_preread_server_name $target {
        server.vpn.0upti.me http;
        default telemt;
    }

    server {
        listen 443 so_keepalive=on;
        listen [::]:443 so_keepalive=on;
        ssl_preread on;
        proxy_pass $target;
    }
  '';
}
