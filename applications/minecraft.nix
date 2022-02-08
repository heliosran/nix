{ pkgs, ... }:
{
  services.minecraft-server = {
    enable = true;

    eula = true;
    declarative = true;

    openFirewall = true;
    package = pkgs.papermc;

    serverProperties = {
      difficulty = "normal";
      motd = "Beep boop.";
    };
  };

  networking.firewall.allowedUDPPorts = [ 19132 ];
}
