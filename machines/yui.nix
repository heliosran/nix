{ pkgs, ... }:
{
  imports = [
    ../platform/rpi4.nix
    ../profiles/server.nix

    ../applications/base/nginx.nix

    ../applications/grafana.nix
    ../applications/prometheus.nix
    ../applications/node_exporter.nix

    ../applications/blackbox_exporter.nix
    ../applications/scrape_router.nix
    ../applications/scrape_sayaka.nix

    ../applications/n8n.nix
    ../applications/redis.nix
  ];

  users.groups.acme = { };

  networking = {
    hostName = "yui";

    wireless = {
      enable = true;
      networks.SERN_5GHz = {
        psk = "omegagoodjob";
      };
      extraConfig = "country=RU";
    };
  };

  networking.resolvconf.enable = true;

  environment.systemPackages = with pkgs; [ iw iotop ];

  # make console font readable on 27" 1440p
  console = {
    font = "ter-i32b";
    packages = [ pkgs.terminus_font ];
    earlySetup = true;
  };

  # sensor fuckery
  boot.extraModulePackages = [
    (
      let kernel = pkgs.linux_rpi4; in
      pkgs.stdenv.mkDerivation rec {
        pname = "scd4x";
        version = "5.16-rc6";

        src = ../scd4x;

        hardeningDisable = [ "pic" ];
        makeFlags = [
          "KERNEL_DIR=${kernel.dev}/lib/modules/${kernel.modDirVersion}/build"
          "INSTALL_MOD_PATH=$(out)"
        ];

        nativeBuildInputs = kernel.moduleBuildDependencies;
      }
    )
  ];
}
