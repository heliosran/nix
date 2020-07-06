{
  imports = [
    (
      import (
        builtins.fetchGit {
          url = "git@gitlab.com:bredsky/0upti.me/api.git";
          ref = "master";
        }
      )
    )
  ];

  services.zero-uptime-api = {
    enable = true;
    listenAddress = "127.0.0.1:8000";
  };

  services.nginx.virtualHosts."api.0upti.me" = {
    forceSSL = true;
    useACMEHost = "main";

    locations = {
      "/" = {
        proxyPass = "http://localhost:8000";
      };
    };
  };
}
