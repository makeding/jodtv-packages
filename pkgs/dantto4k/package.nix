{
  lib,
  stdenv,
  fetchFromGitHub,
  pkg-config,
  openssl,
  pcsclite,
  tsduck,
}:

stdenv.mkDerivation rec {
  pname = "dantto4k";
  version = "unstable-2026-12-15";

  src = fetchFromGitHub {
    owner = "nekohkr";
    repo = "dantto4k";
    rev = "6bf8cdfdc1dd4f0723956970cf4ed3533c67067b";
    hash = "sha256-rYShWZaytH2dWIreS2Lz+aoMq8Almh+gDesIiH9OOTw=";
  };

  asioSrc = fetchFromGitHub {
    owner = "chriskohlhoff";
    repo = "asio";
    rev = "03ae834edbace31a96157b89bf50e5ee464e5ef9";
    hash = "sha256-PBoa4OAOOmHas9wCutjz80rWXc3zGONntb9vTQk3FNY=";
  };

  nativeBuildInputs = [
    pkg-config
  ];

  buildInputs = [
    openssl
    pcsclite
    tsduck
  ];

  postPatch = ''
    # Some standard library versions do not expose uint8_t through <memory>.
    # Skip this workaround once upstream includes a fixed-width integer header.
    if ! grep -Eq '^[[:space:]]*#[[:space:]]*include[[:space:]]*[<"](cstdint|stdint\.h)[>"]' src/tlvTableFactory.h; then
      sed -i '1i#include <cstdint>' src/tlvTableFactory.h
    fi

    substituteInPlace Makefile \
      --replace-fail 'TSDUCK_INC = $(shell pkg-config --cflags-only-I tsduck)' \
                    'TSDUCK_INC = -I${tsduck}/include/tsduck -I${tsduck}/include/tscore' \
      --replace-fail 'TSDUCK_LIB = $(shell pkg-config --libs tsduck)' \
                    'TSDUCK_LIB = -L${tsduck}/lib -L${lib.getLib openssl}/lib -ltsduck -ltscore -lcrypto' \
      --replace-fail "-Ithirdparty/asio/asio/include" "-I${asioSrc}/asio/include"
  '';

  enableParallelBuilding = true;

  doCheck = true;

  checkPhase = ''
    runHook preCheck

    $CXX -std=c++20 -I src ${./aes-ctr-test.cpp} src/aes.cpp -o aes-ctr-test
    ./aes-ctr-test

    runHook postCheck
  '';

  installPhase = ''
    runHook preInstall

    install -D -m 0755 build/dantto4k $out/bin/dantto4k

    runHook postInstall
  '';

  meta = {
    description = "MMT/TLV to MPEG-2 TS Converter";
    homepage = "https://github.com/nekohkr/dantto4k";
    license = lib.licenses.asl20;
    platforms = lib.platforms.linux;
    maintainers = [ lib.maintainers.huggy ];
  };
}
