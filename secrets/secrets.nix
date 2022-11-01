let
  keys = import ../keys.nix;
in
  with keys; {
    "chinatsu.age".publicKeys = [k900 konata];
    "dns.age".publicKeys = [k900 konata kos-mos];
    "password.age".publicKeys = [k900 sayaka sayaka_wsl yuki yuki_wsl misaka konata kos-mos yui];
    "pleroma.age".publicKeys = [k900 konata];
    "vaultwarden.age".publicKeys = [k900 konata];
    "wireguard.age".publicKeys = [k900 konata];
  }
