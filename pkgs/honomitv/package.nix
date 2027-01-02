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
    version = "0.15.0-dev-unstable-2027-01-02";
    src = fetchFromGitHub {
      owner = "makeding";
      repo = "HonomiTV";
      rev = "5d6134f2a6b7d6af0141281322dd2c132d26bd1a";
      hash = "sha256-V1YlJuQSMmNHJuI0v2CZrldF9vqcBhZtC29zWSME5NE=";
    };
    yarnHash = "sha256-bS5lvDdrxQXXjdp/7Q7ni+KyGFO+kEZtH5QPvSdXe6c=";
    description = "HonomiTV fork of KonomiTV: Kept Organized, Notably Optimized, Modern Interface TV media server";
    homepage = "https://github.com/makeding/HonomiTV";
  }
)
