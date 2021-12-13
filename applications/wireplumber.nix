{ pkgs, ... }:
let
  package = pkgs.stdenv.mkDerivation rec {
    pname = "wireplumber";
    version = "0.4.5";

    src = pkgs.fetchFromGitLab {
      domain = "gitlab.freedesktop.org";
      owner = "pipewire";
      repo = "wireplumber";
      rev = version;
      sha256 = "sha256-EQw1hVQ0rsB9CWOBtcP1enpIwkHmNTr3AJm3rFiJpsw=";
    };

    mesonFlags = [
      "-Dsystem-lua=true"
      "-Delogind=disabled"
    ];

    nativeBuildInputs = with pkgs; [
      meson
      pkg-config
      ninja

      # for docs
      (python39.withPackages (ps: with ps; [
        sphinx
        sphinx_rtd_theme
        breathe
        lxml
      ]))
      doxygen
      graphviz

      gobject-introspection
    ];

    buildInputs = with pkgs; [
      glib
      systemd
      lua5_4
      pipewire
    ];
  };
in
{
  environment.systemPackages = [ package ];
  systemd.packages = [ package ];
  systemd.user.services.wireplumber.wantedBy = [ "pipewire.service" ];
  services.pipewire.media-session.enable = false;
}
