let
  keys = with import ../../../../keys.nix; [
    k900
    miyuki
  ];
in
{
  "lasuite-meet/secrets.age".publicKeys = keys;
  "livekit/ingress-secrets.age".publicKeys = keys;
  "livekit/keys.age".publicKeys = keys;
}
