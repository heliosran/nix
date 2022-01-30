{ pkgs, inputs, ... }:

let
  keys = import ../../keys.nix;
in
{
  imports = [ inputs.agenix.nixosModules.age ];

  i18n.defaultLocale = "en_US.UTF-8";
  nix = {
    # FIXME: merge this back into mixins/nix-config when 2.6 builds on darwin
    package = pkgs.nix_2_6;

    gc.dates = "daily";

    # FIXME: merge this back into mixins/nix-config when nix-darwin updates
    settings = {
      trusted-users = [ "k900" ];
      show-trace = true;

      experimental-features = [ "nix-command" "flakes" ];

      builders-use-substitutes = true;

      substituters = [ "https://nix-community.cachix.org" ];
      trusted-public-keys = [
        "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
      ];
    };
  };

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
}
