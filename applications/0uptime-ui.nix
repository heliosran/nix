{ pkgs, ... }:

{
  imports = [
    (
      import (
        builtins.fetchGit {
          url = "git@gitlab.com:bredsky/0upti.me/ui.git";
          ref = "master";
        }
      )
    )
  ];

  services.nginx.virtualHosts."ui.0upti.me" = {
    forceSSL = true;
    useACMEHost = "main";

    root = pkgs.zero-uptime-ui;

    locations = {
      "/" = {
        tryFiles = "$uri $uri/ /index.html";
        extraConfig = ''
          add_header Pragma public;
          add_header Cache-Control "public, no-cache, must-revalidate";
        '';
      };
      "~* \.(css|js|jpg|png)$" = {
        extraConfig = ''
          expires 30d;
          add_header Pragma public;
          add_header Cache-Control "public";
        '';
      };
    };
  };
}
