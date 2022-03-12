{ pkgs, ... }:
{
  services.minecraft-server = {
    enable = true;

    eula = true;
    declarative = true;

    openFirewall = true;
    package = pkgs.callPackage ../hacks/papermc.nix { };

    serverProperties = {
      difficulty = "normal";
      motd = "Beep boop.";
    };
  };

  networking.firewall = {
    allowedTCPPorts = [ 8123 ];
    allowedUDPPorts = [ 19132 ];
  };
}
