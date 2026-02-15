let
  keys = with import ../../../../../keys.nix; [
    k900
    konata
    miyuki
  ];
in
{
  "private-key.age".publicKeys = keys;
}
