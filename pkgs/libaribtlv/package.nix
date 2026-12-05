{
  lib,
  stdenv,
  cmake,
  fetchFromGitHub,
  zlib,
}:

stdenv.mkDerivation {
  pname = "libaribtlv";
  version = "0.6.3-unstable-2026-12-05";

  src = fetchFromGitHub {
    owner = "makeding";
    repo = "libaribtlv";
    rev = "40387fe4e55de37402cff4a445a0fba142b96989";
    hash = "sha256-1wHCkf5TDwiwJhRWr3onyGyhmjBac4200I5WoKDaRr4=";
  };

  nativeBuildInputs = [ cmake ];
  buildInputs = [ zlib ];

  postPatch = ''
    substituteInPlace cmake/libaribtlv.pc.in \
      --replace-fail 'includedir=''${prefix}/@CMAKE_INSTALL_INCLUDEDIR@' \
        'includedir=@CMAKE_INSTALL_FULL_INCLUDEDIR@'
  '';

  doCheck = true;

  meta = {
    description = "ARIB MMT/TLV demuxing library";
    homepage = "https://github.com/makeding/libaribtlv";
    license = lib.licenses.mit;
    platforms = lib.platforms.unix;
    maintainers = [ lib.maintainers.huggy ];
  };
}
