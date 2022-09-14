let
  keys = import ../keys.nix;
in
  with keys; {
    "chinatsu.age".publicKeys = [k900 konata umaru];
    "dns.age".publicKeys = [k900 konata kos-mos umaru];
    "password.age".publicKeys = [k900 sayaka sayaka_wsl yuki yuki_wsl misaka konata kos-mos umaru yui];
    "vaultwarden.age".publicKeys = [k900 konata umaru];
    "wireguard.age".publicKeys = [k900 konata umaru];
  }
