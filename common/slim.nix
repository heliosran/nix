{
  # save some space on servers
  boot.enableContainers = false;
  environment.defaultPackages = [ ];
  system.disableInstallerTools = true;
  documentation.enable = false;

  services.journald.extraConfig = "SystemMaxUse=100M";
}
