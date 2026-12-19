{
  lib,
  stdenv,
  fetchFromGitHub,
  fetchFromGitLab,
  meson,
  ninja,
  pkg-config,
  gettext,
  makeWrapper,
  cairo,
  pango,
  fontconfig,
  json_c,
  curl,
  wayland,
  wayland-protocols,
  wayland-scanner,
  wlroots_0_19,
  libxkbcommon,
  pixman,
  libdrm,
  systemd,
  pcsclite,
  libaribtlv,
  augma-protocol,
  augma-fonts,
  augma-player,
  augma-plugin-jikkyo,
  recisdb,
  mirakc-arib,
}:
let
  wlroots = wlroots_0_19.overrideAttrs (old: {
    version = "0.18.3";
    src = fetchFromGitLab {
      domain = "gitlab.freedesktop.org";
      owner = "wlroots";
      repo = "wlroots";
      rev = "0.18.3";
      hash = "sha256-D8RapSeH+5JpTtq+OU8PyVZubLhjcebbCBPuSO5Q7kU=";
    };
    env = (old.env or { }) // {
      NIX_CFLAGS_COMPILE = toString (
        (old.env.NIX_CFLAGS_COMPILE or "") + " -Wno-error=switch"
      );
    };
  });
in
stdenv.mkDerivation {
  pname = "augma";
  version = "unstable-2026-12-18";
  src = fetchFromGitHub {
    owner = "augma-osd";
    repo = "augma";
    rev = "a7eb3d8c47e5b4d8167ba8e5889d43a0b4a6d5c7";
    sha256 = "01604gni4nwvsypzw5mm9g3nmp8vdzcbf837c65s08mx48vg0nbr";
  };
  nativeBuildInputs = [
    meson
    ninja
    pkg-config
    gettext
    wayland-scanner
    makeWrapper
  ];
  buildInputs = [
    cairo
    pango
    fontconfig
    json_c
    curl
    wayland
    wayland-protocols
    wlroots
    libxkbcommon
    pixman
    libdrm
    systemd
    pcsclite
    libaribtlv
    augma-protocol
  ];
  mesonFlags = [
    "-Dcompositor=enabled"
    "-Dwayland=enabled"
  ];
  postPatch = ''
    substituteInPlace osd/src/core/tuner_hotplug.c --replace-fail /usr/bin/recisdb ${recisdb}/bin/recisdb --replace-fail /usr/bin/mirakc-arib ${mirakc-arib}/bin/mirakc-arib
    substituteInPlace osd/src/backend/device/ota.c --replace-fail /usr/bin/systemd-run ${systemd}/bin/systemd-run
    substituteInPlace dist/systemd/augma-compositor.service dist/systemd/augma-osd.service --replace-fail /usr/bin/augma- $out/bin/augma-
  '';
  postInstall = ''
    ln -s ${augma-fonts}/share/augma/fonts $out/share/augma/fonts
    ln -s ${augma-plugin-jikkyo}/share/augma/plugins $out/share/augma/plugins
    wrapProgram $out/bin/augma-osd --prefix PATH : ${lib.makeBinPath [ augma-player ]}
  '';
  meta = {
    description = "Wayland TV OSD framework";
    homepage = "https://github.com/augma-osd/augma";
    license = lib.licenses.mit;
    platforms = lib.platforms.linux;
  };
}
