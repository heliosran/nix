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
in
{
  imports = [ ./rk3588.nix ];

  hardware.deviceTree.name = "rockchip/rk3588-orangepi-5-max.dtb";

  system.build = {
    diskImage = import "${inputs.nixpkgs}/nixos/lib/make-disk-image.nix" {
      name = "orangepi5max-disk-image";
      copyChannel = false;
      inherit config lib pkgs;
    };
    # FIXME: upstream after 2025.07 stable
    uboot = crossPkgs.buildUBoot {
      version = "v2025.07-rc2";
      src = pkgsHost.fetchFromGitLab {
        domain = "source.denx.de";
        owner = "u-boot";
        repo = "u-boot";
        tag = "v2025.07-rc2";
        hash = "sha256-1xL3Xk7t0gCPJFCWWsHy40s9XoTvvFcVXmYOsc/QWCg=";
      };
      patches = [ ];

      defconfig = "orangepi-5-max-rk3588_defconfig";
      extraMeta.platforms = [ "aarch64-linux" ];

      BL31 = "${crossPkgs.armTrustedFirmwareRK3588}/bl31.elf";
      ROCKCHIP_TPL = pkgsHost.rkbin.TPL_RK3588;

      filesToInstall = [
        "u-boot.itb"
        "idbloader.img"
        "u-boot-rockchip.bin"
        "u-boot-rockchip-spi.bin"
      ];
    };
  };
}
