{
  lib,
  stdenv,
  fetchFromGitHub,
  pkg-config,
  wayland-scanner,
  wayland,
  wayland-protocols,
  libglvnd,
  SDL2,
  mpv-unwrapped,
  curl,
  fltk,
  augma-protocol,
  libaribtlv,
  tlvdemux,
}:
stdenv.mkDerivation {
  pname = "augma-player";
  version = "unstable-2026-12-09";
  src = fetchFromGitHub {
    owner = "augma-osd";
    repo = "augma-player";
    rev = "af6241cbefa378acb1d212ceef6f6c49a361bd3b";
    sha256 = "0105nnxk9qdmmz7zhyyw7dqmh2sv1wr2j32a042vdqhw1hxfc0dz";
  };
  nativeBuildInputs = [
    pkg-config
    wayland-scanner
  ];
  buildInputs = [
    wayland
    wayland-protocols
    libglvnd
    SDL2
    mpv-unwrapped
    curl
    fltk
    augma-protocol
    libaribtlv
    tlvdemux
  ];
  postPatch = ''
    substituteInPlace Makefile \
      --replace-fail '$(DTV_ROOT)/libaribtlv/include' '${libaribtlv}/include' \
      --replace-fail '$(DTV_ROOT)/tlvdemux/include' '${tlvdemux}/include' \
      --replace-fail '$(DTV_ROOT)/tlvdemux/build/libaribtlv' '${libaribtlv}/lib' \
      --replace-fail '$(DTV_ROOT)/tlvdemux/build' '${tlvdemux}/lib' \
      --replace-fail 'PKGS += wayland-client wayland-egl egl glesv2 sdl2' 'PKGS += wayland-client wayland-egl egl glesv2 gl sdl2'
  '';
  makeFlags = [ "PREFIX=$(out)" ];
  meta = {
    description = "Augma player";
    homepage = "https://github.com/augma-osd/augma-player";
    license = lib.licenses.mit;
    platforms = lib.platforms.linux;
  };
}
