{
  inputs,
  modulesPath,
  pkgs,
  ...
}: {
  imports = [
    "${modulesPath}/installer/cd-dvd/installation-cd-graphical-calamares-plasma5.nix"
  ];

  boot.kernelPackages = pkgs.linuxPackages_latest;

  # Kill ZFS so it doesn't prevent building latest kernel
  nixpkgs.overlays = [
    (_: prev: {
      zfs = prev.zfs.overrideAttrs (_: {
        meta.platforms = [];
      });

      firefox = inputs.firefox.packages.${pkgs.system}.firefox-nightly-bin;
    })
  ];
}
