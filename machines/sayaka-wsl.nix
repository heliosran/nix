{
  pkgs,
  lib,
  ...
}: {
  imports = [../shared/base/kos-mos-builder.nix];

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

  wsl.nativeSystemd = true;

  # FIXME: what is going on here
  i18n.defaultLocale = lib.mkForce "C.UTF-8";
}
