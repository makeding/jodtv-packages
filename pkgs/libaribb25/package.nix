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
    rev = "99b21d6b20cef2f9674df2100434248938d41d04";
    hash = "sha256-SzvrfXKWTrrUlCtHFZdHKq/f7d2t/Wgd+SsAz0MnUtg=";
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
