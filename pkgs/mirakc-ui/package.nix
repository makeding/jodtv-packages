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
  version = "unstable-2026-12-31";

  src = fetchFromGitHub {
    owner = "ansanloms";
    repo = "mirakc-ui";
    rev = "5e0409ce8f911575f81cf0a492df8fa5312fdb66";
    hash = "sha256-g/ijVnTN/vx7HIKgag48hWH80XqFb56TJ9rTpwXGjug=";
  };

  nodejs = nodejs_26;
  npmDepsHash = "sha256-e5+3RiG8CHSYcWnOWjo3CZCPnvUjFRYU3QFNJr+sC1E=";
  makeCacheWritable = true;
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
