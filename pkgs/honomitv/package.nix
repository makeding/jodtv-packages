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
      rev = "599c15e5d286149f3f0a58e015fc6d9813679d77";
      hash = "sha256-mcWPqi+h/AYdNq6ydDJi1IZcox8yXg/if3toWbIa+2Q=";
    };
    yarnHash = "sha256-/dvP1R2062QMU2faGONSdayTF1bTDWi8jowAJCXAHmM=";
    description = "HonomiTV fork of KonomiTV: Kept Organized, Notably Optimized, Modern Interface TV media server";
    homepage = "https://github.com/makeding/HonomiTV";
  }
)
