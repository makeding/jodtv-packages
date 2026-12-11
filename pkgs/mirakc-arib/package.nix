{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  ninja,
  autoconf,
  automake,
  libtool,
  pkg-config,
  dos2unix,
}:

stdenv.mkDerivation rec {
  pname = "mirakc-arib";
  version = "0.24.44-unstable-2026-12-11";

  src = fetchFromGitHub {
    owner = "makeding";
    repo = "mirakc-arib";
    rev = "d4d262abdba60a31c64e04c00f95d6eba2f9d32f";
    fetchSubmodules = true;
    hash = "sha256-D3kJFFl8FoSx8yxq0ktZDCaHHsyzTN39ZmldrZJKwcI=";
  };

  nativeBuildInputs = [
    cmake
    ninja
    autoconf
    automake
    libtool
    pkg-config
    dos2unix
  ];
  # Select the upstream CI branch, patched below to honor Nix's worker count.
  MIRAKC_ARIB_CI = "1";
  cmakeFlags = [ "-DCMAKE_POLICY_VERSION_MINIMUM=3.5" ];

  postPatch = ''
    # The fetched tree has no .git directories; its vendored sources are pristine.
    substituteInPlace CMakeLists.txt --replace-fail 'git checkout -f && ' ""
    substituteInPlace CMakeLists.txt \
      --replace-fail 'set(NPROC 1)' 'set(NPROC "$ENV{NIX_BUILD_CORES}")'
    printf '#!/bin/sh\nprintf "source-archive\\n"\n' > scripts/tag-or-hash
    # TSDuck's recursive make uses this shell for recipes and $(shell ...).
    substituteInPlace vendor/tsduck-arib/Makefile.common \
      --replace-fail '/bin/bash' '${stdenv.shell}'
    patchShebangs scripts vendor/aribb24 vendor/tsduck-arib
  '';

  buildPhase = ''
    runHook preBuild
    # Each vendor project has its own worker pool; do not multiply those pools.
    cmake --build . --target vendor --parallel 1
    cmake --build . --parallel "$NIX_BUILD_CORES"
    runHook postBuild
  '';
  installPhase = ''
    runHook preInstall
    install -Dm755 bin/mirakc-arib $out/bin/mirakc-arib
    runHook postInstall
  '';
  doInstallCheck = true;
  installCheckPhase = ''
    $out/bin/mirakc-arib --version | grep -F '${lib.versions.majorMinorPatch version}'
    $out/bin/mirakc-arib --help >/dev/null
  '';

  meta = {
    description = "ARIB transport stream tools for mirakc";
    homepage = "https://github.com/makeding/mirakc-arib";
    license = lib.licenses.gpl2Plus;
    platforms = lib.platforms.linux;
    mainProgram = "mirakc-arib";
    maintainers = [ lib.maintainers.huggy ];
  };
}
