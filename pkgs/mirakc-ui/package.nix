{
  lib,
  buildNpmPackage,
  fetchFromGitHub,
  nodejs_26,
  makeWrapper,
  ffmpeg-headless,
  tsreadex,
}:

buildNpmPackage {
  pname = "mirakc-ui";
  version = "unstable-2026-12-10";

  src = fetchFromGitHub {
    owner = "ansanloms";
    repo = "mirakc-ui";
    rev = "8ae5fbc4f04a96e493ec9674c77c81ac01e50e5b";
    hash = "sha256-hinX9gug8tKZ1ENLhmXRVGW7ysqkKFbPyIn+zsAtgX4=";
  };

  nodejs = nodejs_26;
  npmDepsHash = "sha256-qCsbPkH9r6661cRc7psSl94yBgTdmh0h93tp7aIrOjA=";
  nativeBuildInputs = [ makeWrapper ];

  installPhase = ''
    runHook preInstall
    mkdir -p $out/lib/mirakc-ui/client $out/bin
    cp -r client/dist $out/lib/mirakc-ui/client/
    cp -r server node_modules package.json $out/lib/mirakc-ui/
    makeWrapper ${lib.getExe nodejs_26} $out/bin/mirakc-ui \
      --chdir $out/lib/mirakc-ui \
      --prefix PATH : ${lib.makeBinPath [ ffmpeg-headless tsreadex ]} \
      --add-flags "$out/lib/mirakc-ui/server/main.ts"
    runHook postInstall
  '';

  meta = {
    description = "Web interface for mirakc";
    homepage = "https://github.com/ansanloms/mirakc-ui";
    license = lib.licenses.mit;
    mainProgram = "mirakc-ui";
    platforms = lib.platforms.unix;
  };
}
