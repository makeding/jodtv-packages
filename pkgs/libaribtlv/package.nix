{
  lib,
  stdenv,
  cmake,
  fetchFromGitHub,
  zlib,
}:

stdenv.mkDerivation {
  pname = "libaribtlv";
  version = "0.6.3-unstable-2026-12-04";

  src = fetchFromGitHub {
    owner = "makeding";
    repo = "libaribtlv";
    rev = "0e6aa94b17e7df728b9dfae31e39e81652f0491a";
    hash = "sha256-bEZwG6xV0PvC+LbPJOtv2LIlKGO1N5y7sydMqAUGcuU=";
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
