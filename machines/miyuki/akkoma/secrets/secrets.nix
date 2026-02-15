let
  keys = with import ../../../../keys.nix; [
    k900
    miyuki
  ];
in
{
  "vapid/private-key.age".publicKeys = keys;
  "vapid/public-key.age".publicKeys = keys;
  "joken-default-signer.age".publicKeys = keys;
  "live-view-signing-salt.age".publicKeys = keys;
  "secret-key-base.age".publicKeys = keys;
  "signing-salt.age".publicKeys = keys;
}
