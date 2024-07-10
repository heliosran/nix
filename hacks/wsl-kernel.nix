{ linuxManualConfig, fetchFromGitHub }:
linuxManualConfig rec {
  pname = "linux-wsl";
  version = "6.6.36.3";
  modDirVersion = "${version}-microsoft-standard-WSL2";

  src = fetchFromGitHub {
    owner = "microsoft";
    repo = "WSL2-Linux-Kernel";
    rev = "linux-msft-wsl-${version}";
    hash = "sha256-kNNEJ81rlM0ns+bdiiSpYcM2hZUFjXb7EgGgHEI7b04=";
  };

  configfile = "${src}/Microsoft/config-wsl";
  allowImportFromDerivation = true;
}
