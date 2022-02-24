{ lib, pkgs, ... }:

let
  pkg = pkgs.buildGoModule rec {
    pname = "mtg";
    version = "2.1.4";

    src = pkgs.fetchFromGitHub {
      owner = "9seconds";
      repo = "mtg";
      rev = "v${version}";
      sha256 = "sha256-uuJqEq+WPoBmJIWjclodZAc0yZG22GbuYk0uuNhNWkI=";
    };

    vendorSha256 = "sha256-ZqOdHH68srblAl+xMsrWVTPJst6flXAPH4OcBn2bbqg=";

    # tests access the network
    doCheck = false;
  };
in
{
  age.secrets.mtg.file = ../secrets/mtg.age;

  systemd = {
    services = {
      mtg = {
        description = "MTG Telegram proxy";
        wantedBy = [ "multi-user.target" ];
        after = [ "network-online.target" ];
        serviceConfig = {
          Restart = "always";
          ExecStart = "${pkg}/bin/mtg run /run/agenix/mtg";
        };
      };
    };
  };

  networking.firewall.allowedTCPPorts = [ 443 ];
}
