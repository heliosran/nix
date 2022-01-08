{ pkgs, nodejs-14_x, stdenv, lib, python2, cmake }:

let
  nodePackages = import ./node-composition.nix {
    inherit pkgs;
    nodejs = nodejs-14_x;
    inherit (stdenv.hostPlatform) system;
  };
in
nodePackages.n8n.override {
  nativeBuildInputs = with pkgs.nodePackages; [
    node-pre-gyp

    # these are required by:
    # n8n -> sqlite3@5.0.2 -> cpu_features@0.0.2 -> node-gyp@3.8.0
    cmake
    python2
  ];

  dontUseCmakeConfigure = true;

  meta = with lib; {
    description = "Free and open fair-code licensed node based Workflow Automation Tool";
    maintainers = with maintainers; [ freezeboy ];
    license = licenses.asl20;
  };
}
