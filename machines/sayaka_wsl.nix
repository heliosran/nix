{
  nix.buildMachines = [{
    sshUser = "root";
    hostName = "yui.home";
    system = "aarch64-linux";
    maxJobs = 2;
    speedFactor = 10000;
    supportedFeatures = [ "kvm" ];
  }];
}
