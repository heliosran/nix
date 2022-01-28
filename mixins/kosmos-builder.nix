{
  nix.buildMachines = [{
    sshUser = "root";
    hostName = "kos-mos.0upti.me";
    system = "aarch64-linux";
    maxJobs = 2;
    speedFactor = 10000;
    supportedFeatures = [ "big-parallel" ];
  }];
}
