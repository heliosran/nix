{
  linuxManualConfig,
  fetchFromGitHub,
  ubootTools,
  ...
}:
(linuxManualConfig {
  version = "5.10.110-rockchip-rk3588";
  modDirVersion = "5.10.110";

  src = fetchFromGitHub {
    owner = "armbian";
    repo = "linux-rockchip";
    rev = "57139b9b7c211879e7b1701f97fe8c1270ed880c";
    hash = "sha256-7xQniebNod6ajF6SCnFXIvoZ3zE9naVCImol3CrVvsg=";
  };

  configfile = ./orangepi5_config;

  extraMeta.branch = "5.10";

  allowImportFromDerivation = true;
})
.overrideAttrs (old: {
  name = "k"; # dodge uboot length limits
  nativeBuildInputs = old.nativeBuildInputs ++ [ubootTools];
})
