{
  lib,
  stdenv,
  fetchFromGitHub,
  meson,
  ninja,
  pkg-config,
}:

stdenv.mkDerivation {
  pname = "augma-protocol";
  version = "1.1.0-unstable-2026-12-12";

  src = fetchFromGitHub {
    owner = "augma-osd";
    repo = "augma-protocol";
    rev = "16065d953bfd2d397b45282a9e2be7b6771d6133";
    hash = "sha256-ehzCiV5y7s9jUJh4aduvSxSeUh82o5KVaI4wnSEQF78=";
  };

  nativeBuildInputs = [ meson ninja pkg-config ];
  doCheck = true;

  meta = {
    description = "Augma IPC and broadcast feed protocol";
    homepage = "https://github.com/augma-osd/augma-protocol";
    license = lib.licenses.mit;
    platforms = lib.platforms.unix;
  };
}
