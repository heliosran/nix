{
  heroic-unwrapped,
  heroic,
}:
heroic.override {
  heroic-unwrapped = heroic-unwrapped.overrideAttrs (old: {
    patches =
      old.patches
      or []
      ++ [
        ./kill-discord-rpc.diff
        ./non-steam-shortcuts.diff
      ];
  });
}
