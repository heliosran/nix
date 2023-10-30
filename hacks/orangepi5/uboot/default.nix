{
  fetchFromGitLab,
  fetchFromGitHub,
  buildUBoot,
  stdenv,
}: let
  ubootSrc = fetchFromGitLab {
    domain = "source.denx.de";
    owner = "u-boot";
    repo = "u-boot";
    rev = "d9650a48234058c645d1a07951c3d2cf129427e6";
    hash = "sha256-w3EAIKLMlIb6GPPvL98qnyvhaDtUlcmyHkDFh4az+I0=";
  };

  rkbin = fetchFromGitHub {
    owner = "rockchip-linux";
    repo = "rkbin";
    rev = "b4558da0860ca48bf1a571dd33ccba580b9abe23";
    hash = "sha256-KUZQaQ+IZ0OynawlYGW99QGAOmOrGt2CZidI3NTxFw8=";
  };

  uboot = buildUBoot {
    version = "2024.01-rc1";
    src = ubootSrc;
    patches = [./sata.patch];

    defconfig = "orangepi-5-rk3588s_defconfig";
    extraMeta.platforms = ["aarch64-linux"];

    ROCKCHIP_TPL = "${rkbin}/bin/rk35/rk3588_ddr_lp4_2112MHz_lp5_2736MHz_v1.12.bin";
    BL31 = "${rkbin}/bin/rk35/rk3588_bl31_v1.40.elf";

    filesToInstall = [".config" "u-boot.itb" "idbloader.img" "u-boot-rockchip.bin" "u-boot-rockchip-spi.bin"];

    extraConfig = ''
      CONFIG_ROCKCHIP_SPI_IMAGE=y
      CONFIG_SATA=y
      CONFIG_CMD_SATA=y
    '';
  };
in
  uboot.overrideAttrs (_: {
    # FIXME: remove DTC=
    makeFlags = ["CROSS_COMPILE=${stdenv.cc.targetPrefix}"];
  })
