{
  python311,
  matrix-synapse,
}: let
  python3 = python311.override {
    packageOverrides = _: prev: {
      cython = prev.cython.overridePythonAttrs (_: rec {
        version = "0.29.33";
        src = prev.fetchPypi {
          pname = "Cython";
          inherit version;
          hash = "sha256-UEB2TEpNLOlko5XaJPDRrlgUSZXauSxrlvRMP01yKGo=";
        };
        patches = [];
      });
    };
  };
  synapse = matrix-synapse.override {inherit python3;};
in
  synapse
