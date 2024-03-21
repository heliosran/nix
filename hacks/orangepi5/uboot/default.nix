{ubootOrangePi5}:
ubootOrangePi5.overrideAttrs (old: {
  patches = old.patches or [] ++ [./sata.patch];

  extraConfig = ''
    CONFIG_SATA=y
    CONFIG_CMD_SATA=y
  '';
})
