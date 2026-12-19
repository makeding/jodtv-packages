{
  lib,
  stdenv,
  fetchFromGitHub,
  pkg-config,
  gtk3,
  gtk-layer-shell,
  libsoup_3,
  json_c,
  pango,
  wayland,
}:
stdenv.mkDerivation {
  pname = "augma-plugin-jikkyo";
  version = "unstable-2026-12-10";
  src = fetchFromGitHub {
    owner = "augma-osd";
    repo = "augma-plugin-jikkyo";
    rev = "2d14b17b6aedd269d5ecba8db2507cf3bf6dfcff";
    sha256 = "159ccnml5zmg0rc8pzwgcm1bra6r6xxh8fsq03qy78aas1byb7jv";
  };
  nativeBuildInputs = [ pkg-config ];
  buildInputs = [
    gtk3
    gtk-layer-shell
    libsoup_3
    json_c
    pango
    wayland
  ];
  makeFlags = [ "PREFIX=$(out)" ];
  meta = {
    description = "Augma live commentary plugin";
    homepage = "https://github.com/augma-osd/augma-plugin-jikkyo";
    license = lib.licenses.mit;
    platforms = lib.platforms.linux;
  };
}
