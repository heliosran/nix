{ inputs, ... }:
{
  imports = [
    inputs.splitbrain.nixosModules.splitbrain
  ];

  services.splitbrain.enable = true;

  systemd.services."kresd@" = {
    after = [ "splitbrain.service" ];
    overrideStrategy = "asDropin";
  };
}
