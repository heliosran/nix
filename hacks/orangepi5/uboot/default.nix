{ubootOrangePi5}:
(ubootOrangePi5.override (old: {
  filesToInstall = old.filesToInstall ++ ["u-boot-rockchip-spi.bin"];
}))
.overrideAttrs (old: {
  patches = old.patches or [] ++ [./sata.patch];

  extraConfig = ''
    CONFIG_ROCKCHIP_SPI_IMAGE=y
    CONFIG_SATA=y
    CONFIG_CMD_SATA=y
  '';
})
