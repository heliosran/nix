{
  modulesPath,
  pkgs,
  ...
}: {
  imports = [
    "${modulesPath}/installer/cd-dvd/installation-cd-graphical-calamares-plasma5.nix"
    ../../utils/no-zfs.nix
  ];

  boot.kernelPackages = pkgs.linuxPackages_latest;
}
