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
      rev = "c91137bf192a1770d634dd649aa9d2e15b3680e7";
      hash = "sha256-OrauVqieaAz5EYMzkQc9sAWolOHBtissv8y6sw4qY5s=";
    };
    npmDepsHash = "sha256-QN8K91xKwUbyKEtaYjMCSb8JshkYx74DW6SHHxVN/Sk=";
    clientNpmDepsHash = "sha256-XMLBpsQ7nIexHKFtt8tyE9/qLOx7dXBe1za3o1l7K38=";
    extraRuntimePackages = [ tsreplace ];
  }
)
