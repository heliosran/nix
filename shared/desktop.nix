{
  imports = [
    ./desktop-base.nix
    ./base/dev-tools.nix
  ];

  home-manager.users.k900.imports = [ ./home/graphical.nix ];
}
