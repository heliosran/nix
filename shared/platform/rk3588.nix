{ pkgsHost, inputs, ... }:
let
  crossPkgs = pkgsHost.pkgsCross.aarch64-multiplatform;
in
{
  boot = {
    kernelPackages = crossPkgs.linuxPackagesFor (
      crossPkgs.buildLinux {
        version = "6.10.0-rc6";
        modDirVersion = "6.10.0-rc6";
        src = inputs.linux-rockchip-collabora;
        extraMeta.branch = "6.10";
      }
    );

    loader = {
      grub.enable = false;
      generic-extlinux-compatible.enable = true;
    };

    growPartition = true;

    initrd.kernelModules = [
      "ahci_dwc"
      "phy_rockchip_naneng_combphy"
    ];
    consoleLogLevel = 7;
  };

  hardware.graphics.enable = true;

  # FIXME: disgusting hack to make throttling work.
  # Writing 0 to emul_temp is supposed to disable temperature emulation.
  # Why does it work? I don't know. Probably it kicks some internal thing?
  services.udev.extraRules = ''
    KERNEL=="thermal_zone0", ATTR{emul_temp}="0"
  '';

  fileSystems = {
    "/" = {
      device = "/dev/disk/by-label/nixos";
      fsType = "ext4";
      options = [ "noatime" ];
    };
  };
}
