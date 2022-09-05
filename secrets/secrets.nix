let
  keys = import ../keys.nix;
in
  with keys; {
    "chinatsu.age".publicKeys = [k900 konata umaru];
    "dns.age".publicKeys = [k900 konata kos-mos umaru];
    "netdata-auth.age".publicKeys = [k900 konata umaru];
    "netdata-notifications.age".publicKeys = [k900 konata umaru];
    "password.age".publicKeys = [k900 sayaka sayaka_wsl yuki yuki_wsl misaka konata kos-mos umaru yui];
    "vaultwarden.age".publicKeys = [k900 konata umaru];
    "wireguard.age".publicKeys = [k900 konata umaru];
    "wireguard-kosmos.age".publicKeys = [k900 kos-mos];
    "wireguard-yui.age".publicKeys = [k900 yui];
  }
