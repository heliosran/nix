{
  imports = [
    ../shared/platform/cm3588-nas.nix
    ../shared/server.nix
  ];

  powerManagement.cpuFreqGovernor = "schedutil";
}
