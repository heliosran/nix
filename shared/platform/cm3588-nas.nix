{
  config,
  lib,
  pkgs,
  pkgsHost,
  inputs,
  ...
}:
let
  crossPkgs = pkgsHost.pkgsCross.aarch64-multiplatform;
  uboot = crossPkgs.callPackage ../../hacks/cm3588/uboot { };
in
{
  imports = [ ./rk3588.nix ];

  hardware.deviceTree.name = "rockchip/rk3588-nanopc-cm3588-nas.dtb";

  system.build = {
    emmcImage = import "${inputs.nixpkgs}/nixos/lib/make-disk-image.nix" {
      name = "cm3588-emmc-image";
      copyChannel = false;
      inherit config lib pkgs;
      postVM = ''
        dd if=${uboot}/u-boot-rockchip.bin of=$diskImage seek=$(( 0x8000 )) oflag=seek_bytes conv=notrunc
      '';
    };
    inherit uboot;
  };
}
