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
      rev = "0d8465feb65002b652f40930708aeb1b0558217c";
      hash = "sha256-H1c7z0vHAoD0qza/u4OtFnl3G0NN306p5ykzhKtGU4k=";
    };
    yarnHash = "sha256-bS5lvDdrxQXXjdp/7Q7ni+KyGFO+kEZtH5QPvSdXe6c=";
    description = "HonomiTV fork of KonomiTV: Kept Organized, Notably Optimized, Modern Interface TV media server";
    homepage = "https://github.com/makeding/HonomiTV";
  }
)
