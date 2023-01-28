{
  nix.buildMachines = [
    {
      protocol = "ssh-ng";
      hostName = "yui.home";
      system = "aarch64-linux";
      maxJobs = 2;
      speedFactor = 1;
      supportedFeatures = ["kvm" "nixos-test"];
    }
    {
      protocol = "ssh-ng";
      hostName = "qb.home";
      system = "aarch64-linux";
      maxJobs = 4;
      speedFactor = 3;
      supportedFeatures = ["big-parallel" "kvm" "nixos-test"];
    }
  ];
}
