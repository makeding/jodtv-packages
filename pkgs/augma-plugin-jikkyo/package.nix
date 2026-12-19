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
  version = "unstable-2026-12-19";
  src = fetchFromGitHub {
    owner = "augma-osd";
    repo = "augma-plugin-jikkyo";
    rev = "32bb41dae9ff2cf1059eb031944788c7f68ea0e1";
    sha256 = "sha256-S6pkV/ggpYemVQCFeBxZ/tg5yPMZ1fjNvagWlg/1wZA=";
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
