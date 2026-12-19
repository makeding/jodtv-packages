{
  description = "Japanese digital TV packages and NixOS modules";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable-small";
    pyproject-nix = {
      url = "github:pyproject-nix/pyproject.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    uv2nix = {
      url = "github:pyproject-nix/uv2nix";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.pyproject-nix.follows = "pyproject-nix";
    };
    pyproject-build-systems = {
      url = "git+https://github.com/pyproject-nix/build-system-pkgs";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.pyproject-nix.follows = "pyproject-nix";
      inputs.uv2nix.follows = "uv2nix";
    };
  };

  outputs =
    inputs@{ self, nixpkgs, ... }:
    let
      lib = nixpkgs.lib;
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "aarch64-darwin"
      ];
      forAllSystems = lib.genAttrs systems;
      pkgsFor =
        system:
        import nixpkgs {
          inherit system;
          overlays = [ self.overlays.default ];
        };

    in
    {
      lib = import ./lib { inherit lib; };
      overlays.default = import ./overlay.nix { inherit inputs; };
      # Complete definitions for native source/dependency maintenance, including
      # packages whose final binaries are not supported on this system.
      legacyPackages = forAllSystems (
        system:
        import ./pkgs {
          inherit (pkgsFor system) callPackage;
          inherit inputs;
        }
      );
      packages = forAllSystems (
        system:
        let
          all = self.legacyPackages.${system};
          darwin = [
            "a865r-firmware"
            "augma-protocol"
            "magicvision-firmware"
            "epgstation-h"
            "epgstation-upstream"
            "hiraku"
            "libaribb61"
            "libaribtlv"
            "mirakc-ui"
            "psisiarc"
            "psisimux"
            "tsreadex"
            "tsreplace"
            "ffmpeg-libaribtlv"
          ];
          x86Only = [
            "edcb-wine"
            "intel-media-sdk-h"
            "qsvencc"
            "nvencc"
          ];
          names =
            if system == "aarch64-darwin" then
              darwin
            else if system == "aarch64-linux" then
              lib.subtractLists x86Only (builtins.attrNames all)
            else
              builtins.attrNames all;
        in
        lib.getAttrs (lib.subtractLists [ "libaribb61" ] names) all // {
          bump-nix-update = (pkgsFor system).nix-update;
        }
      );

      nixosModules = {
        packages = {
          nixpkgs.overlays = [ self.overlays.default ];
        };
        default = {
          imports = with self.nixosModules; [
            packages
            dtv
            edcb-wine
            honomitv
          ];
        };
        edcb-wine = ./modules/edcb-wine;
        casproxyserver = ./modules/casproxyserver.nix;
        hirakud = ./modules/hirakud.nix;
        honomitv = ./modules/honomitv;
        mirakc = ./modules/mirakc.nix;
        mirakc-ui = ./modules/mirakc-ui.nix;
        epgstation = ./modules/epgstation.nix;
        dtv = ./modules/dtv;
      };
      checks = forAllSystems (
        system:
        import ./checks {
          inherit self nixpkgs;
          pkgs = pkgsFor system;
        }
      );
      formatter = forAllSystems (system: nixpkgs.legacyPackages.${system}.nixfmt);
    };
}
