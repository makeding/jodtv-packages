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
    version = "0.15.0-dev-unstable-2026-12-31";
    src = fetchFromGitHub {
      owner = "makeding";
      repo = "HonomiTV";
      rev = "5bd4c8837bc25f6d5ee6d522c6a651d7807fff1a";
      hash = "sha256-2ZGGhp9KlY0iQ1g4UAgwceHpk0LQ+mgcP8kQWuegynQ=";
    };
    yarnHash = "sha256-/dvP1R2062QMU2faGONSdayTF1bTDWi8jowAJCXAHmM=";
    description = "HonomiTV fork of KonomiTV: Kept Organized, Notably Optimized, Modern Interface TV media server";
    homepage = "https://github.com/makeding/HonomiTV";
  }
)
