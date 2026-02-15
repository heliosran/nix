let
  keys = with import ../../../../keys.nix; [
    k900
    qb
  ];
in
{
  "notification-config.age".publicKeys = keys;
}
