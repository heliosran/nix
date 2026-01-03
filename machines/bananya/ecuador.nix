{ inputs, ... }:
{
  imports = [
    inputs.ecuador.nixosModules.default
  ];

  services.ecuador.enable = true;

  environment.etc."alloy/ecuador.alloy".text = ''
    scrape_local "ecuador" {
      name = "ecuador"
      port = 9009
    }
  '';
}
