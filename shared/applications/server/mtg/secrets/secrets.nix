let
  keys = with import ../../../../../keys.nix; [
    k900
    konata
    miyuki
  ];
in
{
  "config.age".publicKeys = keys;
}
