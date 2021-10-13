{
  imports = [
    ../base/wsl.nix
    ../common/environment.nix
    ../common/dev-environment.nix
  ];

  networking.hostName = "sayaka";

  nix.buildMachines = [{
    sshUser = "root";
    hostName = "yui.home";
    system = "aarch64-linux";
    maxJobs = 2;
    speedFactor = 10000;
  }];
}
