{
  nix.buildMachines = [
    {
      protocol = "ssh-ng";
      hostName = "qb";
      system = "aarch64-linux";
      maxJobs = 2;
      speedFactor = 3;
      supportedFeatures = [
        "big-parallel"
        "kvm"
        "nixos-test"
      ];
    }
  ];
}
