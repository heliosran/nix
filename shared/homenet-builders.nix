{
  nix.buildMachines = [
    {
      protocol = "ssh-ng";
      hostName = "qb";
      system = "aarch64-linux";
      maxJobs = 4;
      speedFactor = 3;
      supportedFeatures = ["big-parallel" "kvm" "nixos-test"];
    }
  ];
}
