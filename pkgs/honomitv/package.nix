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
callPackage ./build.nix (
  builtins.removeAttrs args [ "fetchFromGitHub" ]
  // {
    inherit
      pyproject-nix
      uv2nix
      pyproject-build-systems
      pythonInterpreter
      ;
    pname = "honomitv";
    generateLogos = true;
    version = "0.15.0-dev-unstable-2026-12-05";
    src = fetchFromGitHub {
      owner = "makeding";
      repo = "HonomiTV";
      rev = "5bdff37b0aba02a631d285948138ea6a13282dba";
      hash = "sha256-MMV0xqedYb1GJdLtAMLXXcNr0RkSckfGkpJgXWCbiJg=";
    };
    yarnHash = "sha256-RVZ8OcFgt115hCffq7UPMjy02QMU68hQmdnFdOMoje4=";
    description = "HonomiTV fork of KonomiTV: Kept Organized, Notably Optimized, Modern Interface TV media server";
    homepage = "https://github.com/makeding/HonomiTV";
  }
)
