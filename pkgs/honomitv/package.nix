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
    version = "0.15.0-dev-unstable-2027-01-01";
    src = fetchFromGitHub {
      owner = "makeding";
      repo = "HonomiTV";
      rev = "f4543f16b201919b0dd435cef1b0efd21881b54b";
      hash = "sha256-3rMHEKBW2bPptLEoXQC7SjIjKIJDNLcnRt84kdMbm+4=";
    };
    yarnHash = "sha256-bS5lvDdrxQXXjdp/7Q7ni+KyGFO+kEZtH5QPvSdXe6c=";
    description = "HonomiTV fork of KonomiTV: Kept Organized, Notably Optimized, Modern Interface TV media server";
    homepage = "https://github.com/makeding/HonomiTV";
  }
)
