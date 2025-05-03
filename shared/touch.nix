{ lib, pkgs, ... }:
{
  environment.systemPackages = [
    pkgs.maliit-framework

    # Awful hack
    (pkgs.maliit-keyboard.overrideAttrs (old: {
      qtWrapperArgs = old.qtWrapperArgs or [ ] ++ [
        "--set"
        "QT_QUICK_CONTROLS_STYLE"
        "org.kde.breeze"
      ];
    }))

    pkgs.plasma-keyboard
  ];

  # Provide theme for awful hack
  services.desktopManager.plasma6.enableQt5Integration = lib.mkForce true;
}
