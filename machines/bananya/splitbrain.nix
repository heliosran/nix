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
        { name = "invent.kde.org"; }
        { name = "gitlab.freedesktop.org"; }
        { name = "bt4gprx.com"; }
        { name = "googlevideo.com"; }
        { name = "crates.io"; }
        { name = "gog.com"; }
        { name = "git.ryujinx.app"; }
        { name = "starrails.com"; }
        { name = "8bitdo.com"; }
        {
          name = "gamepass.com";
          action = "Clear";
        }
        {
          name = "xboxlive.com";
          action = "Clear";
        }
        {
          name = "xboxservices.com";
          action = "Clear";
        }
        { name = "visualstudio.com"; }
        {
          name = "msedge.net";
          action = "Clear";
        }
        { name = "licdn.com"; }
        {
          name = "azureedge.net";
          action = "Clear";
        }
        {
          name = "vscode-cdn.net";
          action = "Clear";
        }
        {
          name = "msn.com";
        }
        {
          name = "bing.com";
          action = "Clear";
        }
        {
          name = "warframe.com";
          action = "Clear";
        }
        {
          name = "cache.nixos.org";
          action = "Clear";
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
        {
          url = "https://reestr.rublacklist.net/api/v3/domains/";
          jsonpath = "$[*]";
        }
        {
          url = "https://reestr.rublacklist.net/api/v3/dpi/";
          jsonpath = "$[*].domains[*]";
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
