{ pkgs, ... }:
{
  services = {
    resolved.enable = false;

    kresd = {
      enable = true;
      package = pkgs.knot-resolver.override { extraFeatures = true; };
      instances = 4;

      listenPlain = [ "53" ];

      extraConfig = builtins.readFile ./kresd.lua;
    };
  };

  environment.etc."alloy/kresd.alloy".text = ''
    scrape_url "kresd" {
      name = "kresd"
      url  = "localhost:8453"
    }
  '';

  networking.firewall.interfaces.br-lan.allowedUDPPorts = [ 53 ];
}
