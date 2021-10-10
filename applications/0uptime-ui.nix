{ zero-uptime-ui, ... }:

{
  services.nginx.virtualHosts."0upti.me" = {
    forceSSL = true;
    useACMEHost = "main";

    root = zero-uptime-ui.defaultPackage.${builtins.currentSystem};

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
