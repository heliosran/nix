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
        # iptv
        {
          name = "mts.ru";
          action = "Clear";
        }
        {
          name = "kion.ru";
          action = "Clear";
        }

        # blocked things
        { name = "8bitdo.com"; }
        { name = "afnix.fr"; }
        { name = "anker.com"; }
        { name = "arenanetworks.com"; }
        { name = "azureedge.net"; }
        { name = "battle.net"; }
        { name = "blizzard.com"; }
        { name = "bsky.app"; }
        { name = "bsky.network"; }
        { name = "bsky.social"; }
        { name = "bt4gprx.com"; }
        { name = "btdig.com"; }
        { name = "cachix.org"; }
        { name = "cdn.winget.microsoft.com"; }
        { name = "crates.io"; }
        { name = "dolphin-emu.org"; }
        { name = "forkos.org"; }
        { name = "gamepass.com"; }
        { name = "gitlab.com"; }
        { name = "gitlab.freedesktop.org"; }
        { name = "gog.com"; }
        { name = "hetzner.cloud"; }
        { name = "hetzner.com"; }
        { name = "invent.kde.org"; }
        { name = "jpopsuki.eu"; }
        { name = "live.com"; }
        { name = "lix.systems"; }
        { name = "msedge.net"; }
        { name = "msn.com"; }
        { name = "mtgarena.com"; }
        { name = "ncplatform.net"; }
        { name = "nexusmods.com"; }
        { name = "nixos.org"; }
        { name = "notion.so"; }
        { name = "office.com"; }
        { name = "politico.com"; }
        { name = "politico.eu"; }
        { name = "prod.do.dsp.mp.microsoft.com"; }
        { name = "proxy.golang.org"; }
        { name = "ryujinx.app"; }
        { name = "starrails.com"; }
        { name = "staticwars.com"; }
        { name = "steamdb.info"; }
        { name = "steamos.cloud"; }
        { name = "storeedgefd.dsx.mp.microsoft.com"; }
        { name = "theaudiodb.com"; }
        { name = "themoviedb.org"; }
        { name = "thetvdb.com"; }
        { name = "twitch.tv"; }
        { name = "update.code.visualstudio.com"; }
        { name = "wizards.com"; }
        { name = "xboxlive.com"; }
        { name = "xboxservices.com"; }
      ];

      address_lists = [
        { url = "https://antifilter.network/download/ip.lst"; }
        { url = "https://antifilter.network/download/ip6.lst"; }
        { url = "https://github.com/1andrevich/Re-filter-lists/blob/main/community_ips.lst"; }
        { url = "https://antifilter.network/downloads/custom.lst"; }
        { url = "https://community.antifilter.download/list/community.lst"; }
        { url = "https://core.telegram.org/resources/cidr.txt"; }
      ];

      domain_lists = [
        # {
        #   url = "https://registry.ctreserve.de/api/v3/domains/";
        #   jsonpath = "$[*]";
        # }
        { url = "https://antifilter.download/list/domains.lst"; }
        {
          url = "https://community.antifilter.download/list/domains.lst";
          preload = true;
        }
        {
          url = "https://raw.githubusercontent.com/1andrevich/Re-filter-lists/refs/heads/main/ooni_domains.lst";
        }
        {
          url = "https://raw.githubusercontent.com/1andrevich/Re-filter-lists/refs/heads/main/community.lst";
          preload = true;
        }
      ];
    };
  };

  systemd.services = {
    unbound.after = [ "splitbrain.service" ];

    splitbrain = {
      after = [
        "amneziawg.service"
        "any-uplink.service"
      ];
      wants = [
        "amneziawg.service"
        "any-uplink.service"
      ];
    };
  };

  environment.etc."alloy/splitbrain.alloy".text = ''
    scrape_local "splitbrain" {
      name = "splitbrain"
      port = 53535
    }
  '';
}
