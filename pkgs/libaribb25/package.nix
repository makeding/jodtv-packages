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
  version = "0.2.10-unstable-2026-10-22";

  src = fetchFromGitHub {
    owner = "tsukumijima";
    repo = "libaribb25";
    rev = "0676da1cb1e43792555e127a6c062363af7d35c7";
    hash = "sha256-1Ro9quedX3aSnIhPhxlGbNw4wZyWyhoJmhaWjXDJEO4=";
  };

  patches = [ ./mail-events.patch ];

  nativeBuildInputs = [
    cmake
    pkg-config
  ];
  buildInputs = [
    pcsclite
  ] ++ lib.optional stdenv.hostPlatform.isLinux asio;
  cmakeFlags = lib.optional (stdenv.hostPlatform.isLinux && libaribb61 != null) "-DLIBARIBB61_SOURCE_DIR=${libaribb61.src}";

  enableParallelBuilding = true;
  CXXFLAGS = "-std=c++20";
  meta = {
    description = "Cross-platform ARIB STD-B1 and ARIB STD-B25 decoder library";
    homepage = "https://github.com/tsukumijima/libaribb25";
    license = lib.licenses.asl20;
    platforms = lib.platforms.all;
    maintainers = [ lib.maintainers.huggy ];
    replace = [ "aribb25" ];
  };
}
