{lib, ...}: {
  wsl.nativeSystemd = true;
  i18n.defaultLocale = lib.mkForce "C.UTF-8";
}
