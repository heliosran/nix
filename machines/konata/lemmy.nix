{
  services = {
    lemmy = {
      enable = true;

      database.createLocally = true;
      nginx.enable = true;

      settings = {
        hostname = "lemmy.0upti.me";
        setup = {
          admin_username = "K900";
          site_name = "lemmy.0upti.me";
        };
      };
    };

    nginx.virtualHosts."lemmy.0upti.me" = {
      forceSSL = true;
      useACMEHost = "main";
      kTLS = true;
    };
  };
}
