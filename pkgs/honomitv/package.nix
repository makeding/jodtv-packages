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
    version = "0.15.0-dev-unstable-2026-12-03";
    src = fetchFromGitHub {
      owner = "makeding";
      repo = "HonomiTV";
      rev = "09e16caf12a13b795de2b2992cc9cafeeaafee7e";
      hash = "sha256-2p+4UWug1fOOOy6JJ/VUCx0MZPjtOB9q4D1AwXyFmMs=";
    };
    yarnHash = "sha256-+Q1lLqLDDXVLaA0k0I2VUu17dFq8ObToTg4sVfTWKZg=";
    description = "HonomiTV fork of KonomiTV: Kept Organized, Notably Optimized, Modern Interface TV media server";
    homepage = "https://github.com/makeding/HonomiTV";
  }
)
