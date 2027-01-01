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
    version = "0.15.0-dev-unstable-2027-01-01";
    src = fetchFromGitHub {
      owner = "tsukumijima";
      repo = "KonomiTV";
      rev = "7fedb18d5c800a64d74743446ca036d52fa6e46d";
      hash = "sha256-IjNP5T3Izi3DIezYbVIfKmnRRSAxH5bMI6Tm+Op6DTk=";
    };
    yarnHash = "sha256-5ZTWnF7of2QN/XTo7Ouk9xQoh2PmHhyAS9fiHAWFLjI=";
    description = "KonomiTV: Kept Organized, Notably Optimized, Modern Interface TV media server";
    homepage = "https://github.com/tsukumijima/KonomiTV";
  }
)
