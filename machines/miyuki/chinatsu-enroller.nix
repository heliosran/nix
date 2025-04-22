{ inputs, ... }:
{
  imports = [ inputs.chinatsu.nixosModules.default ];

  age.secrets.chinatsu.file = ../../secrets/chinatsu-enroller.age;

  services = {
    chinatsu = {
      enableEnroller = true;
      configFile = "/run/agenix/chinatsu";
    };
  };
}
