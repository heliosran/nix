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
    kcoreaddons
    ki18n
    wayland
    wayland-protocols
  ];

  cmakeFlags = [
    "-DQtWaylandScanner_EXECUTABLE=${qtwayland}/libexec/qtwaylandscanner"
  ];
}
