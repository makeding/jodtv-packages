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
    version = "3.0.0-beta4-unstable-2026-12-25";
    src = fetchFromGitHub {
      owner = "makeding";
      repo = "EPGStation";
      rev = "4cebaf5bd5853c63e9ea1144d6df8e4c1e9f1432";
      hash = "sha256-MyaeIUrw8tIr8BkloYkqC0SSW3zG0pgEUnFU2QCcukI=";
    };
    npmDepsHash = "sha256-QN8K91xKwUbyKEtaYjMCSb8JshkYx74DW6SHHxVN/Sk=";
    clientNpmDepsHash = "sha256-XMLBpsQ7nIexHKFtt8tyE9/qLOx7dXBe1za3o1l7K38=";
    extraRuntimePackages = [ tsreplace ];
  }
)
