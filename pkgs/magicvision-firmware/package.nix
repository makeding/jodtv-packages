{
  lib,
  stdenvNoCC,
  fetchurl,
  dpkg,
}:

stdenvNoCC.mkDerivation {
  pname = "magicvision-firmware";
  version = "0.4.2+abi4";
  src = fetchurl {
    url = "https://github.com/makeding/mAgicVISION/releases/download/v4-0.4.2/magicvision-firmware_0.4.2%2Babi4_all.deb";
    hash = "sha256-SKAx/MC2yzZs2FWAce/KOv++SAu7I9TRJGjQKqD7p4A=";
  };
  nativeBuildInputs = [ dpkg ];
  dontUnpack = true;
  dontBuild = true;
  installPhase = ''
    runHook preInstall
    mkdir -p "$out/lib/firmware/magicvision"
    for name in firmware.bin firmware-pcie.bin; do
      dpkg-deb --fsys-tarfile "$src" \
        | tar -xOf - "./usr/lib/firmware/magicvision/$name" \
        > "$out/lib/firmware/magicvision/$name"
      test -s "$out/lib/firmware/magicvision/$name"
    done
    runHook postInstall
  '';
  meta = {
    description = "Release firmware for mb86H Series USB receivers";
    homepage = "https://github.com/makeding/mAgicVISION";
    license = lib.licenses.unfree;
    platforms = lib.platforms.unix;
    maintainers = [ lib.maintainers.huggy ];
  };
}
