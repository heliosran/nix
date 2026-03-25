let
  keys = with import ../../../../keys.nix; [
    k900
    miyuki
  ];
in
{
  "data-store-encryption-key.age".publicKeys = keys;
  "turn-secret.age".publicKeys = keys;
}
