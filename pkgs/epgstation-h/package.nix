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
    version = "3.0.0-beta4-unstable-2026-12-31";
    src = fetchFromGitHub {
      owner = "makeding";
      repo = "EPGStation";
      rev = "d86135b084ccd5c7153a362dc3212976f0f9c9c4";
      hash = "sha256-diwporHWrYBELoyjYY0RHCs5QalmMN/7OlPBrLkgL3Y=";
    };
    npmDepsHash = "sha256-m6LN5ms4j/KMAaDDzdVq1oW+NGO4sM8ee+QrJ1A/kXs=";
    clientNpmDepsHash = "sha256-XMLBpsQ7nIexHKFtt8tyE9/qLOx7dXBe1za3o1l7K38=";
    extraRuntimePackages = [ tsreplace ];
  }
)
