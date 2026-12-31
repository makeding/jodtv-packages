{
  self,
  nixpkgs,
  pkgs,
}:
let
  lib = nixpkgs.lib;
  systemOf =
    module:
    lib.nixosSystem {
      system = "x86_64-linux";
      modules = [
        self.nixosModules.default
        {
          system.stateVersion = "26.05";
          boot.isContainer = true;
          nixpkgs.config.allowUnfree = true;
          # Source-only IFDs must use a native fetcher when evaluating Linux on macOS.
          nixpkgs.overlays = [
            (_: _: {
              inherit (pkgs) fetchFromGitHub fetchurl;
            })
          ];
        }
        module
      ];
    };
  selected = (systemOf {
    dtv.tuners = [
      {
        driver = "remote";
        mode = [ "BS4K" ];
        remote.host = "tuner.example";
      }
    ];
  }).pkgs;
  ffmpeg = selected.ffmpeg-headless;
  toolPaths =
    name: package:
    let
      expected = builtins.unsafeDiscardStringContext (
        builtins.toJSON (
          {
            FFmpeg = "${ffmpeg}/bin/ffmpeg";
            FFprobe = "${ffmpeg}/bin/ffprobe";
          }
          // lib.optionalAttrs (package.pname == "honomitv") {
            tlvdemux = "${selected.tlvdemux}/bin/tlvdemux";
          }
          // lib.optionalAttrs (package.nvenccForHost != null) {
            NVEncC = "${package.nvenccForHost}/bin/nvencc";
          }
          // lib.optionalAttrs (package.qsvenccForHost != null) {
            QSVEncC = "${package.qsvenccForHost}/bin/qsvencc";
          }
        )
      );
    in
    pkgs.stdenvNoCC.mkDerivation {
      pname = "${name}-media-tool-paths";
      inherit (package) version src;
      nativeBuildInputs = [ pkgs.python3 ];
      # Exercise the real Linux patch body with native source tools, without
      # executing encoders or building a foreign Python/frontend closure.
      postPatch = builtins.unsafeDiscardStringContext package.postPatch;
      phases = [
        "unpackPhase"
        "patchPhase"
        "checkPhase"
        "installPhase"
      ];
      doCheck = true;
      checkPhase = ''
        python - <<'PY'
        import ast, json
        from pathlib import Path
        constants = ast.parse(Path('server/app/constants.py').read_text())
        libraries = next(n.value for n in ast.walk(constants)
                         if isinstance(n, ast.Assign) and any(isinstance(t, ast.Name)
                            and t.id == 'LIBRARY_PATH' for t in n.targets))
        values = {key.value: value.value for key, value in zip(libraries.keys, libraries.values)
                  if isinstance(key, ast.Constant) and isinstance(value, ast.Constant)}
        for name, path in json.loads('${expected}').items():
            assert values[name] == path, (name, values.get(name))
        startup = ast.parse(Path('server/KonomiTV.py').read_text())
        skipped = [n for n in ast.walk(startup) if isinstance(n, ast.Compare)
                   and isinstance(n.left, ast.Name) and n.left.id == 'library_name'
                   and isinstance(n.ops[0], ast.In) and isinstance(n.comparators[0], ast.List)]
        lists = [ast.literal_eval(n.comparators[0]) for n in skipped]
        expected_skip = set(json.loads('${builtins.toJSON package.uncheckedTools}'))
        assert sum(set(names) == expected_skip for names in lists) == 1, lists
        PY
      '';
      installPhase = "touch $out";
    };
in
{
  honomitv-media-tool-paths = toolPaths "honomitv" selected.honomitv;
  konomitv-media-tool-paths = toolPaths "konomitv" selected.konomitv;
  honomitv-qsv-tool-paths = toolPaths "honomitv-qsv" (selected.honomitv.override { nvencc = null; });
  honomitv-nvenc-tool-paths = toolPaths "honomitv-nvenc" (
    selected.honomitv.override { qsvencc = null; }
  );
  honomitv-software-tool-paths = toolPaths "honomitv-software" (
    selected.honomitv.override {
      qsvencc = null;
      nvencc = null;
    }
  );
  bs4k-selection =
    assert !selected.nvencc.fromSource;
    assert selected.ffmpeg-headless.drvPath == (systemOf { }).pkgs.ffmpeg-headless.drvPath;
    assert lib.hasInfix (builtins.unsafeDiscardStringContext selected.tlvdemux.outPath) (
      builtins.unsafeDiscardStringContext selected.honomitv.postPatch
    );
    pkgs.runCommand "bs4k-dependency-selection" { } "touch $out";
}
