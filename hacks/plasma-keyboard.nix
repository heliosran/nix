{
  src,
  stdenv,
  cmake,
  pkg-config,
  extra-cmake-modules,
  wrapQtAppsHook,
  qtbase,
  qtvirtualkeyboard,
  qtwayland,
  kcmutils,
  kconfig,
  kcoreaddons,
  ki18n,
  wayland,
  wayland-protocols,
}:
stdenv.mkDerivation {
  pname = "plasma-keyboard";
  version = "0-unstable";

  inherit src;

  nativeBuildInputs = [
    cmake
    pkg-config
    extra-cmake-modules
    wrapQtAppsHook
  ];

  buildInputs = [
    qtbase
    qtvirtualkeyboard
    qtwayland
    kcmutils
    kconfig
    kcoreaddons
    ki18n
    wayland
    wayland-protocols
  ];

  qtWrapperArgs = [
    # FIXME: fix this upstream
    "--set QT_VIRTUALKEYBOARD_HUNSPELL_DATA_PATH /run/current-system/sw/share/hunspell/"
  ];

  cmakeFlags = [
    "-DQtWaylandScanner_EXECUTABLE=${qtwayland}/libexec/qtwaylandscanner"
  ];
}
