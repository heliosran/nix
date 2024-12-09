{ inputs, ... }:
{
  imports = [
    inputs.splitbrain.nixosModules.splitbrain
  ];

  services.splitbrain = {
    enable = true;
    settings = {
      bootstrap_dns = "10.11.0.1:53";

      domains = [
        { name = "bt4gprx.com"; }
        { name = "*.gamepass.com"; }
        { name = "*.xboxlive.com"; }
        { name = "*.xboxservices.com"; }
        {
          name = "warframe.com";
          action = "clear";
        }
        {
          name = "cache.nixos.org";
          action = "clear";
        }
      ];

      address_lists = [
        { url = "https://antifilter.download/list/allyouneed.lst"; }
        { url = "https://community.antifilter.download/list/community.lst"; }
      ];

      domain_lists = [
        { url = "https://antifilter.download/list/domains.lst"; }
        {
          url = "https://raw.githubusercontent.com/itdoginfo/allow-domains/main/Russia/inside-raw.lst";
          preload = true;
        }
      ];
    };
  };

  systemd.services."kresd@" = {
    after = [ "splitbrain.service" ];
    overrideStrategy = "asDropin";
  };
}
