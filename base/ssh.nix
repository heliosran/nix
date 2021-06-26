let
  secrets = import (../secrets.nix);
in
{
  services.openssh = {
    enable = true;
    passwordAuthentication = false;
  };

  users.users = {
    root = {
      openssh.authorizedKeys.keys = secrets.sshKeys;
    };
    k900 = {
      openssh.authorizedKeys.keys = secrets.sshKeys;
    };
  };

  networking.firewall.allowedTCPPorts = [ 22 ];
}
