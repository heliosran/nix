{
  fetchFromGitLab,
  fetchFromGitHub,
  buildUBoot,
}: let
  rkbin = fetchFromGitHub {
    owner = "rockchip-linux";
    repo = "rkbin";
    rev = "b4558da0860ca48bf1a571dd33ccba580b9abe23";
    hash = "sha256-KUZQaQ+IZ0OynawlYGW99QGAOmOrGt2CZidI3NTxFw8=";
  };
in
  buildUBoot rec {
    version = "2024.01";

    src = fetchFromGitLab {
      domain = "source.denx.de";
      owner = "u-boot";
      repo = "u-boot";
      rev = "v${version}";
      hash = "sha256-0Da7Czy9cpQ+D5EICc3/QSZhAdCBsmeMvBgykYhAQFw=";
    };

    patches = [
      ./board.patch
    ];

    defconfig = "orangepi-3b-rk3566_defconfig";

    ROCKCHIP_TPL = "${rkbin}/bin/rk35/rk3566_ddr_1056MHz_v1.18.bin";
    BL31 = "${rkbin}/bin/rk35/rk3568_bl31_v1.43.elf";

    # FIXME: seems to not like nixpkgs dtc for some reason
    extraMakeFlags = ["DTC=./scripts/dtc/dtc"];

    filesToInstall = [".config" "u-boot.itb" "idbloader.img" "u-boot-rockchip.bin" "u-boot-rockchip-spi.bin"];

    extraMeta.platforms = ["aarch64-linux"];
  }
