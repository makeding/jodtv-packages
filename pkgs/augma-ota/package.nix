{
  lib,
  stdenvNoCC,
  fetchFromGitHub,
  makeWrapper,
  bash,
  coreutils,
  curl,
  openssh,
  pv,
  dpkg,
  gnused,
  gnutar,
  gzip,
  util-linux,
}:
stdenvNoCC.mkDerivation {
  pname = "augma-ota";
  version = "unstable-2026-12-10";
  src = fetchFromGitHub {
    owner = "augma-osd";
    repo = "augma-ota";
    rev = "9f2d5f0139088b1321a7977b47e093c8cc4bb36f";
    sha256 = "07bsg4ak4f43y3xkdvsmkd7z6rfl4za54mmnq0rm2m4rrr9a1x7f";
  };
  nativeBuildInputs = [ makeWrapper ];
  makeFlags = [ "PREFIX=$(out)" ];
  postInstall = ''
    wrapProgram $out/bin/augma-ota --prefix PATH : ${
      lib.makeBinPath [
        bash
        coreutils
        curl
        openssh
        pv
        dpkg
        gnused
        gnutar
        gzip
        util-linux
      ]
    }
    substituteInPlace $out/lib/systemd/system/augma-ota-{confirm,daily}.service --replace-fail /usr/bin/augma-ota $out/bin/augma-ota
  '';
  meta = {
    description = "Augma OTA updater";
    homepage = "https://github.com/augma-osd/augma-ota";
    platforms = lib.platforms.linux;
  };
}
