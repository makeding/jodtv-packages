args@{
  callPackage,
  fetchFromGitHub,
  tsreplace,
  ...
}:
callPackage ./build.nix (
  builtins.removeAttrs args [
    "callPackage"
    "fetchFromGitHub"
    "tsreplace"
    "stdenv"
  ]
  // {
    version = "3.0.0-beta4-unstable-2027-01-01";
    src = fetchFromGitHub {
      owner = "makeding";
      repo = "EPGStation";
      rev = "5c2f7ec7ea959d46c0cb234ab4eb6cc485de1f49";
      hash = "sha256-0CSPkDKKXZeN4SRzuDocjvIQrkxBWjp8a3EUAwFCVvs=";
    };
    npmDepsHash = "sha256-m6LN5ms4j/KMAaDDzdVq1oW+NGO4sM8ee+QrJ1A/kXs=";
    clientNpmDepsHash = "sha256-XMLBpsQ7nIexHKFtt8tyE9/qLOx7dXBe1za3o1l7K38=";
    extraRuntimePackages = [ tsreplace ];
  }
)
