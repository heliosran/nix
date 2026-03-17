{ lib, ... }:
{
  options.services.nginx.virtualHosts = lib.mkOption {
    type = lib.types.attrsOf (
      lib.types.submodule {
        config = lib.mkOverride 98 {
          http3 = false;
          quic = false;
        };
      }
    );
  };

  config.services.nginx = {
    defaultListen = [
      {
        addr = "0.0.0.0";
        ssl = false;
      }
      {
        addr = "[::]";
        ssl = false;
      }
      {
        addr = "unix:/run/nginx/nginxs.sock";
        ssl = true;
      }
    ];

    appendConfig = ''
      worker_rlimit_nofile 524288;
    '';

    streamConfig = ''
      upstream telemt {
        server 127.0.0.1:3333;
      }
      upstream http {
        server unix:/run/nginx/nginxs.sock;
      }

      map $ssl_preread_server_name $target {
          0upti.me telemt;
          default http;
      }

      server {
          listen 443 so_keepalive=on;
          listen [::]:443 so_keepalive=on;
          ssl_preread on;
          proxy_pass $target;
      }
    '';
  };
}
