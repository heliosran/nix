{ inputs, pkgs, ... }:
{
  imports = [
    inputs.splitbrain.nixosModules.splitbrain
  ];

  environment.systemPackages = [ pkgs.websocat ];

  services.splitbrain = {
    enable = true;
    settings = {
      bootstrap_dns = "10.11.0.1:53";
      bootstrap_interface = "awg";

      domains = [
        { name = "gitlab.com"; }
        { name = "nixos.org"; }
        {
          name = "cache.nixos.org";
          action = "Clear";
        }
        { name = "invent.kde.org"; }
        { name = "gitlab.freedesktop.org"; }
        { name = "bt4gprx.com"; }
        { name = "crates.io"; }
        { name = "gog.com"; }
        { name = "git.ryujinx.app"; }
        { name = "starrails.com"; }
        { name = "8bitdo.com"; }
        {
          name = "notion.so";
          action = "Vpn";
        }
      ];

      address_lists = [
        {
          url = "https://reestr.rublacklist.net/api/v3/ips/";
          jsonpath = "$[*]";
        }
        { url = "https://community.antifilter.download/list/community.lst"; }
      ];

      domain_lists = [
        # {
        #   url = "https://reestr.rublacklist.net/api/v3/domains/";
        #   jsonpath = "$[*]";
        # }
        {
          url = "https://reestr.rublacklist.net/api/v3/ct-domains/";
          jsonpath = "$[*]";
        }
        {
          url = "https://reestr.rublacklist.net/api/v3/dpi/";
          jsonpath = "$[*].domains[*]";
          preload = true;
        }
        {
          url = "https://community.antifilter.download/list/domains.lst";
          preload = true;
        }
        {
          url = "https://raw.githubusercontent.com/1andrevich/Re-filter-lists/refs/heads/main/community.lst";
          preload = true;
        }
      ];
    };
  };

  systemd.services = {
    "kresd@" = {
      after = [ "splitbrain.service" ];
      overrideStrategy = "asDropin";
    };

    splitbrain = {
      after = [ "amneziawg.service" ];
      wants = [ "amneziawg.service" ];
    };
  };

  environment.etc."alloy/splitbrain.alloy".text = ''
    scrape_url "splitbrain" {
      name = "splitbrain"
      url  = "localhost:53535"
    }
  '';
}
