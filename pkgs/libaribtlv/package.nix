{
  lib,
  stdenv,
  cmake,
  fetchFromGitHub,
  zlib,
}:

stdenv.mkDerivation {
  pname = "libaribtlv";
  version = "0.6.3-unstable-2026-12-08";

  src = fetchFromGitHub {
    owner = "makeding";
    repo = "libaribtlv";
    rev = "ceb09cdafc33b3b5f73d247db6746b80b77b8436";
    hash = "sha256-e7dk+JHiXFLWGR2fDQnTQEuQ7feqkxYBUec2LsCqu7k=";
  };

  nativeBuildInputs = [ cmake ];
  propagatedBuildInputs = [ zlib ];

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
