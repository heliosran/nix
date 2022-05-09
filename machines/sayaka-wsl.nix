{pkgs, ...}: {
  imports = [../profiles/mixins/kosmos-builder.nix];

  # set up for bridged networking
  # networking = {
  #  dhcpcd.enable = pkgs.lib.mkForce true;
  #  interfaces.eth0.useDHCP = true;
  #  useHostResolvConf = false;
  #};

  #wsl.wslConf.network = {
  #  generateHosts = false;
  #  generateResolvConf = false;
  #};
}
