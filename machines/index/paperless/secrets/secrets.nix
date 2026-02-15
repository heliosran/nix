let
  keys = with import ../../../../keys.nix; [
    index
    k900
  ];
in
{
  "auth-config.age".publicKeys = keys;
}
