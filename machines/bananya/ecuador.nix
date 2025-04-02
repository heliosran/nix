{ inputs, ... }:
{
  imports = [
    inputs.ecuador.nixosModules.default
  ];

  services.ecuador.enable = true;

  environment.etc."alloy/ecuador.alloy".text = ''
    scrape_url "ecuador" {
      name = "ecuador"
      url  = "localhost:9009"
    }
  '';
}
