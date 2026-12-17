{
  lib,
  stdenv,
  rustPlatform,
  fetchFromGitHub,
  pkg-config,
  libaribb61,
  v4l-utils,
  libaribb25,
  withB61 ? false,
}:
let
  recisdbDvb =
    (v4l-utils.override {
      withGUI = false;
      withBPF = false;
    });
in
rustPlatform.buildRustPackage {
  pname = "recisdb";
  version = "1.4.0-unstable-2026-12-15";
  src = fetchFromGitHub {
    owner = "makeding";
    repo = "recisdb-rs";
    rev = "3728930110b54fbbf096a333b26972490f726093";
    hash = "sha256-/QcOt4KAaBx8KigZWW9bbPDgVE4WLbCWHDMxHAzmDm8=";
  };
  cargoHash = "sha256-gF573BqFFlwDKgPe1vtCG2i+0zOoW36QV+Pdwn/CW44=";
  buildNoDefaultFeatures = true;
  buildFeatures = [
    "bg-runtime"
  ]
  ++ lib.optional withB61 "b61"
  ++ lib.optional stdenv.hostPlatform.isLinux "dvb";
  nativeBuildInputs = [
    pkg-config
    rustPlatform.bindgenHook
  ];
  buildInputs = [
    libaribb25
  ]
  ++ lib.optional withB61 libaribb61
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    recisdbDvb
  ];

  postPatch = ''
    cat > b25-sys/build.rs <<'EOF'
    fn main() {
        pkg_config::Config::new().probe("libaribb25").expect("external libaribb25 is required");
    }
    EOF
    cat > b61-sys/build.rs <<'EOF'
    fn main() {
        pkg_config::Config::new().atleast_version("0.1.0")
            .probe("libaribb61").expect("external libaribb61 is required");
    }
    EOF
  '';
  passthru.libdvbv5 = recisdbDvb;
  meta = {
    description = "ISDB recorder with injectable B25/B61 decoders and Linux DVB support";
    homepage = "https://github.com/makeding/recisdb-rs";
    license = lib.licenses.gpl3Only;
    platforms = lib.platforms.linux;
    mainProgram = "recisdb";
    maintainers = [ lib.maintainers.huggy ];
  };
}
