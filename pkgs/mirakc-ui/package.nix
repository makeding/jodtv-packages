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
  version = "unstable-2026-12-17";

  src = fetchFromGitHub {
    owner = "ansanloms";
    repo = "mirakc-ui";
    rev = "081e371324895a83b0f7068762de0c25c4c5792b";
    hash = "sha256-h1mHxAOuSc/vmLMvIi9jM/uf3nFfw4GhXf0IIwqR3rs=";
  };

  nodejs = nodejs_26;
  npmDepsHash = "sha256-cSkcvUJhEtoSDSdMe40CqCAdiJN1PgmMzPdu4U3QZRM=";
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
