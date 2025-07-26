{
  services = {
    jellyfin = {
      enable = true;
      user = "media";
      group = "media";
      # Jellyfin can't advertise a reverse proxy on DLNA. Ew.
      openFirewall = true;
    };

    nginx = {
      upstreams.jellyfin.servers."127.0.0.1:8096" = { };

      virtualHosts."jellyfin.ts.0upti.me".locations."/" = {
        proxyPass = "http://jellyfin";
        proxyWebsockets = true;
      };
    };
  };

  environment.etc."alloy/jellyfin.alloy".text = ''
    scrape_url "jellyfin" {
      name = "jellyfin"
      url  = "localhost:8096"
    }
  '';
}
