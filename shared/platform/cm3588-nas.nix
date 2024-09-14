{ pkgsHost, ... }:
let
  crossPkgs = pkgsHost.pkgsCross.aarch64-multiplatform;
  uboot = crossPkgs.callPackage ../../hacks/cm3588/uboot { };
in
{
  imports = [ ./rk3588.nix ];

  hardware.deviceTree.name = "rockchip/rk3588-friendlyelec-cm3588-nas.dtb";

  system.build = {
    # FIXME: replace with upstream after 2024.10 release
    inherit uboot;
  };
}
