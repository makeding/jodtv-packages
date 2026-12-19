{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  libaribtlv,
}:
stdenv.mkDerivation {
  pname = "tlvdemux";
  version = "0.4.0-unstable-2026-12-15";
  src = fetchFromGitHub {
    owner = "makeding";
    repo = "tlvdemux";
    rev = "c1c8aa1c8284d5a9d200c0c6d494acf947cdc4e3";
    sha256 = "0ki09vjqdf6vwaaz8sw6qc3472qc9yflkn0067q223h8zi1y1h28";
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
