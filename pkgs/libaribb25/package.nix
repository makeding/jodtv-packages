{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  pkg-config,
  pcsclite,
  asio,
  libaribb61,
}:

stdenv.mkDerivation {
  pname = "libaribb25";
  version = "0.2.10-unstable-2026-12-11";

  src = fetchFromGitHub {
    owner = "makeding";
    repo = "libaribb25";
    rev = "cac3f4b014ebb470de3603baa86055de83b1130d";
    hash = "sha256-839Oo7KQjrKOjpnc+K4HV3t6XYGhN7LlTU/BEFI1GIY=";
  };

  nativeBuildInputs = [
    cmake
    pkg-config
  ];
  buildInputs = [
    pcsclite
  ] ++ lib.optional stdenv.hostPlatform.isLinux asio;
  cmakeFlags = lib.optional stdenv.hostPlatform.isLinux "-DLIBARIBB61_SOURCE_DIR=${libaribb61.src}";

  enableParallelBuilding = true;
  CXXFLAGS = "-std=c++20";
  meta = {
    description = "Cross-platform ARIB STD-B1 and ARIB STD-B25 decoder library";
    homepage = "https://github.com/makeding/libaribb25";
    license = lib.licenses.asl20;
    platforms = lib.platforms.all;
    maintainers = [ lib.maintainers.huggy ];
    replace = [ "aribb25" ];
  };
}
