{
  cmake,
  fetchFromGitLab,
  ffmpeg,
  freerdp,
  lib,
  libsForQt5,
  libva,
  mesa,
  openssl,
  pipewire,
  pkg-config,
  qt6,
  stdenv,
  wayland,
}: let
  extra-cmake-modules = stdenv.mkDerivation {
    pname = "extra-cmake-modules-qt6";
    version = "unstable-2023-08-08";

    src = fetchFromGitLab {
      domain = "invent.kde.org";
      owner = "frameworks";
      repo = "extra-cmake-modules";
      rev = "380397587ebc6206034ab3f9fb9bd94c028dfadb";
      hash = "sha256-yc8Ev1K2nNEyrLTh6NuUglksPkZJ6dA6emnl5WHQkZI=";
    };

    nativeBuildInputs = [cmake];
  };

  kcoreaddons = stdenv.mkDerivation {
    pname = "kcoreaddons-qt6";
    version = "unstable-2023-08-08";

    src = fetchFromGitLab {
      domain = "invent.kde.org";
      owner = "frameworks";
      repo = "kcoreaddons";
      rev = "0ff0637b189caa0e8f4dbb7fb73fb476ab1f51db";
      hash = "sha256-l7sgqQk0ssYdDHnGnV9VjSk94s7/yTqnyeELAM/r8SA=";
    };

    nativeBuildInputs = [cmake extra-cmake-modules qt6.wrapQtAppsHook qt6.qttools];
    buildInputs = [qt6.qtbase qt6.qtdeclarative];
  };

  ki18n = stdenv.mkDerivation {
    pname = "ki18n-qt6";
    version = "unstable-2023-08-08";

    src = fetchFromGitLab {
      domain = "invent.kde.org";
      owner = "frameworks";
      repo = "ki18n";
      rev = "e91d3e79d6fdb2ff184e698603e34bff88406c19";
      hash = "sha256-tq53MD/a6BiCFq0b9plPgdKCkofaAlzbZSBeo8qqRgs=";
    };

    nativeBuildInputs = [cmake extra-cmake-modules qt6.wrapQtAppsHook];
    buildInputs = [qt6.qtbase qt6.qtdeclarative];
  };

  kpipewire = stdenv.mkDerivation {
    pname = "kpipewire-qt6";
    version = "unstable-2023-08-08";

    src = fetchFromGitLab {
      domain = "invent.kde.org";
      owner = "plasma";
      repo = "kpipewire";
      rev = "09462adc6f326f8be0bb46ddbaa6cea53da632ba";
      hash = "sha256-KOkbYsTx5T7f3Q4VVgx5ofPHOPXz8nPOLUt4kcznKz0=";
    };

    nativeBuildInputs = [cmake extra-cmake-modules pkg-config qt6.wrapQtAppsHook];
    buildInputs = [
      qt6.qtbase
      qt6.qtdeclarative
      qt6.qtwayland
      kcoreaddons
      ki18n
      libsForQt5.plasma-wayland-protocols
      ffmpeg
      libva
      mesa
      pipewire
      wayland
    ];
  };

  krdp = stdenv.mkDerivation {
    pname = "krdp";
    version = "unstable-2023-08-08";

    src = fetchFromGitLab {
      domain = "invent.kde.org";
      owner = "plasma";
      repo = "krdp";
      rev = "4f67875a7102f8b6936b2d0cb9f9c065a98f22d4";
      hash = "sha256-EPe/2N6gmyrltCcxAi1SMH8HiIJIBTY+PjHG5Je2MoI=";
    };

    nativeBuildInputs = [cmake extra-cmake-modules qt6.wrapQtAppsHook];
    buildInputs = [
      qt6.qtbase
      qt6.qtwayland
      kpipewire
      freerdp
    ];

    qtWrapperArgs = ["--suffix PATH : ${lib.makeBinPath [openssl]}"];
  };
in
  krdp
