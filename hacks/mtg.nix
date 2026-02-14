{
  lib,
  buildGoModule,
  fetchFromGitHub,
}:

buildGoModule (finalAttrs: {
  pname = "mtg";
  version = "2.1.8";

  src = fetchFromGitHub {
    owner = "9seconds";
    repo = "mtg";
    tag = "v${finalAttrs.version}";
    hash = "sha256-3MTh8GqYotQLbkEbrXhlzPHFZk3HLXHZ9uxQ5yrWSL0=";
  };

  vendorHash = "sha256-g5C30YPVCw2XFZADEAGKp2ROyo6Oo/RwP8NW/mn3Llk=";

  ldflags = [
    "-s"
    "-w"
    "-X=main.version=${finalAttrs.version}"
  ];

  doCheck = false;

  meta = {
    description = "Highly opinionated MTPROTO proxy for Telegram";
    homepage = "https://github.com/9seconds/mtg";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ ];
    mainProgram = "mtg";
  };
})
