{
  nix.buildMachines = [
    {
      hostName = "ssh-ng://kos-mos.0upti.me";
      system = "aarch64-linux";
      maxJobs = 4;
      speedFactor = 10000;
      supportedFeatures = ["big-parallel"];
    }
  ];
}
