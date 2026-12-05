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
  version = "0.2.10-unstable-2026-12-05";

  src = fetchFromGitHub {
    owner = "makeding";
    repo = "libaribb25";
    rev = "07cf5e2e2190e1fc220de430c74cb681d43f4c9a";
    hash = "sha256-RmHFVs1lJ5fYlHETWlfZOZjSSZQV7/ixik8KJCog3NM=";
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
