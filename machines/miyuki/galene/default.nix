{
  inputs,
  lib,
  pkgs,
  ...
}:
let
  defaultGroupConfig = {
    public = true;
    codecs = [
      "vp8"
      "vp9"
      "h264"
      "av1"
      "opus"
    ];
    users = {
      K900 = {
        password = {
          type = "bcrypt";
          key = "$2a$10$ibYBDqERDWFVpqMecJ8.BenJ33wx5lIbNv6zbjK.3UchdEMdwIQCO";
        };
        permissions = "op";
      };
    };
    wildcard-user = {
      password = {
        type = "wildcard";
      };
      permissions = "present";
    };
  };
  makeGroup =
    name: displayName:
    pkgs.writeTextFile {
      name = "galene-group-${name}.json";
      text = builtins.toJSON (defaultGroupConfig // { inherit displayName; });
      destination = "/${name}.json";
    };
  allGroups = {
    "general" = "General";
    "pivo" = "Deep Rock Galactic";
    "tabletop" = "Tabletop & role playing";
  };
in
{
  services = {
    galene = {
      enable = true;

      package = pkgs.galene.overrideAttrs {
        src = inputs.galene;

        vendorHash = "sha256-ps7o9VuaTKYs44FS6g4j/rfqfFSxN2dY9J5d4xAJ4JQ=";
      };

      httpAddress = "127.0.0.1";
      httpPort = 8444;
      insecure = true;

      dataDir = builtins.path {
        path = ./data;
        name = "galene-data";
      };
      groupsDir = pkgs.symlinkJoin {
        name = "galene-groups";
        paths = lib.mapAttrsToList makeGroup allGroups;
      };
    };

    nginx = {
      upstreams.galene.servers."127.0.0.1:8444" = { };

      virtualHosts."chat.0upti.me".locations."/" = {
        proxyPass = "http://galene";
        proxyWebsockets = true;
      };
    };
  };

  networking.firewall = {
    allowedTCPPorts = [ 1194 ];
    allowedUDPPorts = [ 1194 ];
  };
}
