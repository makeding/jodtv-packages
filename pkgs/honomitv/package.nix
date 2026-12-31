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
      rev = "6c21f6f1594475f71df76b0e78a5862d19f49339";
      hash = "sha256-Y9o5aar9Z/vlnL1/Zb+IMqlbR+BGs5lrq+z5RCbdpLo=";
    };
    yarnHash = "sha256-/dvP1R2062QMU2faGONSdayTF1bTDWi8jowAJCXAHmM=";
    description = "HonomiTV fork of KonomiTV: Kept Organized, Notably Optimized, Modern Interface TV media server";
    homepage = "https://github.com/makeding/HonomiTV";
  }
)
