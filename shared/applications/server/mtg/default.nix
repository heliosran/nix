{ pkgs, ... }:
let
  mtg = pkgs.callPackage ../../../../hacks/mtg.nix { };
in
{
  age.secrets."mtg/config".file = ./secrets/config.age;

  systemd.services.mtg = {
    wantedBy = [ "multi-user.target" ];
    after = [ "network-online.target" ];
    wants = [ "network-online.target" ];

    serviceConfig = {
      ExecStart = "${mtg}/bin/mtg run %d/config.toml";
      DynamicUser = true;
      LoadCredential = [ "config.toml:/run/agenix/mtg/config" ];
    };
  };

  networking.firewall.allowedTCPPorts = [ 3333 ];
}
