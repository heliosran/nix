{
  lib,
  rustPlatform,
  fetchFromGitHub,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "telemt";
  version = "3.3.32";

  src = fetchFromGitHub {
    owner = "telemt";
    repo = "telemt";
    tag = finalAttrs.version;
    hash = "sha256-IYqKHOtM41b/SQcFVHDUTqGVQCp8oZGFQtVqNL5DjI8=";
  };

  cargoHash = "sha256-4A3Yy7iOsjA0mEJ3tpb3hRqJhz83A9BZV76hUw2TWGQ=";

  doCheck = false;

  meta = {
    description = "MTProxy for Telegram on Rust + Tokio";
    homepage = "https://github.com/telemt/telemt";
    license = lib.licenses.unfree;
    mainProgram = "telemt";
  };
})
