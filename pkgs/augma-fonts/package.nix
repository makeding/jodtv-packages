{
  lib,
  stdenvNoCC,
  fetchFromGitHub,
}:
stdenvNoCC.mkDerivation {
  pname = "augma-fonts";
  version = "unstable-2026-12-10";
  src = fetchFromGitHub {
    owner = "augma-osd";
    repo = "augma-fonts";
    rev = "f24409eda0bc1726815dddef38791bc6a21f7c7f";
    sha256 = "0z6xrd9vgj7ldjqcz6l6gd92va3fqvcp2arvsfjcnga32xpql70i";
  };
  dontBuild = true;
  installPhase = ''
    install -Dm644 fonts/*.ttf -t $out/share/augma/fonts
    install -Dm644 65-augma-fonts.conf $out/etc/fonts/conf.d/65-augma-fonts.conf
    substituteInPlace $out/etc/fonts/conf.d/65-augma-fonts.conf --replace-fail /usr/share/augma/fonts $out/share/augma/fonts
  '';
  meta = {
    description = "Fonts for Augma";
    homepage = "https://github.com/augma-osd/augma-fonts";
    platforms = lib.platforms.unix;
  };
}
