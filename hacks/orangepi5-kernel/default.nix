{
  lib,
  linuxManualConfig,
  fetchFromGitHub,
  ubootTools,
  ...
}:
(linuxManualConfig {
  version = "5.10.110-rockchip-rk3588";
  modDirVersion = "5.10.110";

  src = fetchFromGitHub {
    owner = "radxa";
    repo = "kernel";
    rev = "ba392dc725fab56eb5847ce04fded8e151c3f4bf";
    hash = "sha256-vCsGkimINy3ibf3SJrzm36YkUI580ODXSoV8STouVDk=";
  };

  configfile = ./orangepi5_config;

  kernelPatches = builtins.map (x: {
    name = x;
    patch = "${./patches}/${x}";
  }) (builtins.attrNames (builtins.readDir ./patches));
  extraMeta.branch = "5.10";

  allowImportFromDerivation = true;
})
.overrideAttrs (old: {
  name = "k"; # dodge uboot length limits
  nativeBuildInputs = old.nativeBuildInputs ++ [ubootTools];
})
