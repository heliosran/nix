{
  nix.buildMachines = [
    {
      protocol = "ssh-ng";
      hostName = "yui.home";
      system = "aarch64-linux";
      maxJobs = 2;
      speedFactor = 10000;
      supportedFeatures = ["big-parallel" "kvm"];
    }
  ];
}
