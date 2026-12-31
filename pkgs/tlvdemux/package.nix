{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  libaribtlv,
}:
stdenv.mkDerivation {
  pname = "tlvdemux";
  version = "unstable-2026-12-31";
  src = fetchFromGitHub {
    owner = "makeding";
    repo = "tlvdemux";
    rev = "1235a77ff43d5ed0e4638d4528e6c72123a357b2";
    sha256 = "sha256-DbhJo9ec8T2iu2zvpiRO8X8IA5x2F5MKpJdIPnFSses=";
  };
  nativeBuildInputs = [ cmake ];
  buildInputs = [ libaribtlv ];
  cmakeFlags = [
    "-DTLVDEMUX_USE_SYSTEM_LIBARIBTLV=ON"
    "-DBUILD_TESTING=OFF"
  ];
  meta = {
    description = "ARIB TLV demultiplexer";
    homepage = "https://github.com/makeding/tlvdemux";
    license = lib.licenses.mit;
    platforms = lib.platforms.unix;
  };
}
