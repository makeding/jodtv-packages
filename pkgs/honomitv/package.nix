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
      rev = "0e2a75a6d1aba1b183799a406727b761a1bdb6c3";
      hash = "sha256-OoUA5khUE+yhyRGqHGCRftuUJ0RpwdPPmHZZn4V8Jco=";
    };
    yarnHash = "sha256-jYY1V/uM2mQGsJ7ZU4xrZMNeXzvdboGih+WdRv+LA4Y=";
    description = "HonomiTV fork of KonomiTV: Kept Organized, Notably Optimized, Modern Interface TV media server";
    homepage = "https://github.com/makeding/HonomiTV";
  }
)
