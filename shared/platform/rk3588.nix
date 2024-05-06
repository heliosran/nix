{
  pkgs,
  pkgsHost,
  inputs,
  ...
}:
let
  crossPkgs = pkgsHost.pkgsCross.aarch64-multiplatform;
in
{
  boot = {
    kernelPackages = crossPkgs.linuxPackagesFor (
      crossPkgs.buildLinux {
        version = "6.9.0-rc7";
        modDirVersion = "6.9.0-rc7";
        src = inputs.linux-rockchip-collabora;
        extraMeta.branch = "6.9";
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

  hardware.opengl.package =
    let
      mesa = pkgs.callPackage ../../hacks/rk3588/mesa {
        galliumDrivers = [ "panfrost" ];
        vulkanDrivers = [ "panfrost" ];
        OpenGL = null;
        Xplugin = null;
        enableGalliumNine = false;
        enableOSMesa = false;
        enableVaapi = false;
        enableVdpau = false;
        enableXa = false;
      };
      mesa-panthor = mesa.overrideAttrs (_: {
        src = inputs.mesa-panthor;
      });
    in
    mesa-panthor.drivers;

  fileSystems = {
    "/" = {
      device = "/dev/disk/by-label/nixos";
      fsType = "ext4";
      options = [ "noatime" ];
    };
  };
}
