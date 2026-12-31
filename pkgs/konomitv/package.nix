args@{
  callPackage,
  fetchFromGitHub,
  python313,
  pyproject-nix,
  uv2nix,
  pyproject-build-systems,
  pythonInterpreter ? python313,
  ...
}:
callPackage ../honomitv/build.nix (
  builtins.removeAttrs args [
    "fetchFromGitHub"
    "python313"
  ]
  // {
    inherit
      pyproject-nix
      uv2nix
      pyproject-build-systems
      pythonInterpreter
      ;
    pname = "konomitv";
    version = "0.15.0-dev-unstable-2026-12-31";
    src = fetchFromGitHub {
      owner = "tsukumijima";
      repo = "KonomiTV";
      rev = "bde5921559daf2c857d32b3f06079ac73ba3c47d";
      hash = "sha256-rtFI7VQR8OLV2lCUUOqNl4FfLPGniZ69u3jIHXc7kMI=";
    };
    yarnHash = "sha256-5ZTWnF7of2QN/XTo7Ouk9xQoh2PmHhyAS9fiHAWFLjI=";
    description = "KonomiTV: Kept Organized, Notably Optimized, Modern Interface TV media server";
    homepage = "https://github.com/tsukumijima/KonomiTV";
  }
)
