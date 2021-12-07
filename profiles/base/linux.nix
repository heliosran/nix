{ pkgs, inputs, ... }:

let
  keys = import ../../keys.nix;
in
{
  imports = [ inputs.agenix.nixosModules.age ];

  i18n.defaultLocale = "en_US.UTF-8";
  nix.gc.dates = "daily";

  services.openssh = {
    enable = true;
    passwordAuthentication = false;
    extraConfig = "AllowAgentForwarding yes";
  };

  age.secrets.password.file = ../../secrets/password.age;

  users = {
    mutableUsers = false;

    users = {
      root = {
        shell = pkgs.zsh;
        openssh.authorizedKeys.keys = [ keys.k900 ];
      };
      k900 = {
        isNormalUser = true;
        passwordFile = "/run/agenix/password";
        extraGroups = [ "wheel" ];
        shell = pkgs.zsh;
        openssh.authorizedKeys.keys = [ keys.k900 ];
      };
    };
  };

  documentation.nixos.enable = true;
}
