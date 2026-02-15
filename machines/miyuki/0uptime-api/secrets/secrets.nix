let
  keys = with import ../../../../keys.nix; [
    k900
    miyuki
  ];
in
{
  "livekit-api-key.age".publicKeys = keys;
}
