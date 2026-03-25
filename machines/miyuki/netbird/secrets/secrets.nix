let
  keys = with import ../../../../keys.nix; [
    k900
    miyuki
  ];
in
{
  "data-store-encryption-key.age".publicKeys = keys;
  "relay-secret.age".publicKeys = keys;
  "turn-password.age".publicKeys = keys;
}
