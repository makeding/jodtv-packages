# jodtv-packages

## Shared CAS proxy and database management

Configure A once (the example network must be replaced with your own):

```nix
services.casproxyserver = {
  enable = true;
  openFirewall = true;
  settings = {
    listenIp = "192.0.2.10";
    port = 24000;
    allowedIps = [ "192.0.2.0/24" ];
  };
};
```

On B (Colmena), reference A directly:

```nix
{ nodes, ... }: {
  dtv.casProxy = nodes.A.config.dtv.exports.casProxy;
}
```

Local BS4K/B61 capture through Mirakurun or Hirakud automatically passes
`--cas-proxy` to recisdb. Set a tuner's `casProxy = null` to use its local
reader. A wildcard listener needs `services.casproxyserver.advertiseAddress`
reachable from B. A retains control of its allowlist and firewall.

EPGStation's existing NixOS module already manages MariaDB startup, database
creation and password provisioning; hosts need not duplicate `initialDatabases`
or `ensureUsers`. With local Mirakurun configured, enable it with
`dtv.epgstation.enable = true;`. The module generates a private database password
once during activation; an explicit `database.passwordFile` remains unchanged.
Existing data and credentials are retained. See
[service ownership](docs/service-ownership.md) for the contract and validation.

[日本語](README.md) | **English**

Japanese digital TV packages and reusable NixOS modules.

## Use from a NixOS flake

```nix
inputs.jodtv-packages = {
  url = "github:makeding/jodtv-packages";
};
```

Import the modules you need:

```nix
imports = [
  inputs.jodtv-packages.nixosModules.packages
  inputs.jodtv-packages.nixosModules.dtv
];
dtv.tuners = [ { driver = "pt3"; } ];
dtv.hirakud.enable = true;
```

The `packages` module installs the package overlay. Individual service modules
leave the package set to the consumer, so an existing overlay stack and local
overrides keep their ordering. Importing a module does not enable a service.
The flake input uses this repository's pinned nixpkgs. Making it follow the
consumer's nixpkgs can change the standalone package derivations from those
built in CI and reduce binary cache hits. The overlay and modules use the
consumer's package set, so their cache hits also depend on its dependencies.
To use packages without modules, add `inputs.jodtv-packages.overlays.default` to
`nixpkgs.overlays`. The default module includes the overlay and all service
modules with services off.
Mirakurun uses the upstream NixOS module; the EPGStation module extends the
upstream service with database password initialization and the external EPG updater.

The tuner module builds drivers against the consuming system's
`boot.kernelPackages`. It does not choose a kernel, channel map, networking,
storage or host-specific module parameters. Compact PT3 entries provide default
device numbering; PX4 and mAgicVISION entries include their pinned firmware.
Other required firmware and device-specific settings remain the consumer's responsibility.
PT3, upstream PX4, mAgicVISION, Siano, TBS6812 and A865R drivers are included. The experimental
PX4 PC/SC plugin is not packaged; external readers remain separate packages. `px4-drv` and `magicvision` are also exported for the default Nixpkgs kernel; the DTV module
builds the same definition against the consumer's kernel. Other kernel-driver
derivations remain private to the module interface.

`packages.x86_64-linux` exposes the full package set. The aarch64-linux output
omits the four architecture-specific bundles/encoders listed below. The aarch64-darwin output contains Hiraku, libaribtlv, PSI/SI tools,
mmt2ts, tsreadex, tsreplace and the FFmpeg patchset. Output lists are explicit to keep
source-dependent packages from forcing evaluation of unrelated tools.
An output's presence is not a claim that it was built on that platform. HonomiTV and the FFmpeg patchset require source-dependent evaluation;
`--option allow-import-from-derivation false` reports those requirements explicitly.

CI builds both Linux outputs on native runners (`ubuntu-24.04` and
`ubuntu-24.04-arm`) at one pinned revision. Each architecture builds and uploads
shared derivations before its package matrix. Manual package selections are
intersected with each platform's exports; unknown names fail. Cache GC runs only
after both architectures succeed and protects both architectures for the current
and previous retained revisions.

ARM Linux includes HonomiTV/KonomiTV with FFmpeg; the bundled QSVEncC/NVEncC
encoders are unavailable there. The four excluded packages are `edcb-wine` (Windows x64/Wine), `intel-media-sdk-h`
and `qsvencc` (Intel stack), and `nvencc` (amd64 bundle and x86 CUDA source setup).
CI build success does not verify tuner, smart-card or GPU operation.

`nix build .#mmt2ts` builds the standalone Linux/macOS package containing
`mmt2ts`, `ts2mmt` and `mmtcut` for MMT/TLV and MPEG-2 TS conversion, inspection,
verification and time-range extraction. See the
[package contract](pkgs/mmt2ts/README.md) for usage and validation boundaries.

Select the converter for Mirakurun's non-remote BS4K tuners in configuration:

```nix
dtv.mmtsConverter = "mmt2ts"; # or "dantto4k" (the default)
```

Only the selected converter is added as a dependency. Per-tuner
`mmtsDecoder = false` disables conversion. Override the selected package through
`dtv.packages.mmt2ts` or `dtv.packages.dantto4k`.

## Binary cache

To use prebuilt packages from [jodtv.cachix.org](https://jodtv.cachix.org),
add this to your NixOS configuration:

```nix
nix.settings = {
  extra-substituters = [ "https://jodtv.cachix.org" ];
  extra-trusted-public-keys = [
    "jodtv.cachix.org-1:aYGvlIzrrtKlHUyKX+FP/hsgELT8SeaPnMeAn2tQDG4="
  ];
};
```

This preserves existing cache settings. Nix uses the cache when the same
derivation is available; different nixpkgs revisions or overrides may require a local build.

## BS4K media processing

`dtv.bs4k` is a sibling of `dtv.tuners`. An enabled tuner with `"BS4K"` in
its `mode` enables it automatically. For remote streams or recording-only hosts:

```nix
dtv.bs4k = true;
```

This selects `ffmpeg-libaribtlv` for FFmpeg/FFprobe, QSVEncC, NVEncC, tsreplace,
both TV server variants (including PyAV), both EPGStation variants and
Amatsukaze's native media components. NVEncC and the affected Amatsukaze tools
are rebuilt from source; binary bundles cannot gain MMTS support through PATH.
Without BS4K the normal packages remain selected. Explicitly disabling it while
an enabled tuner requires BS4K is an evaluation error.

Use the host's configured `pkgs` when selecting a package, for example
`services.honomitv.package = pkgs.konomitv`. Packages from a separate flake
evaluation, including plain `nix run .#...`, do not inherit NixOS options.
Source builds need a Linux builder; NVEncC additionally uses CUDA redistributables.

## Amatsukaze and NVEncC

`amatsukaze` builds `AmatsukazeCLI`, `AmatsukazeGenLogo` and their shared
libraries from source on x86_64 and aarch64 Linux.

```sh
nix run .#amatsukaze -- --help
nix build .#amatsukaze
nix run .#nvencc -- --help
```

The upstream binary bundle, server, WebUI and its NixOS service are not included.
`dtv.bs4k = true` links the same package against the selected FFmpeg.
NVEncC remains an independent x86_64 Linux package requiring unfree permission
and the host's working NVIDIA driver.

## EDCB under Wine

On an x86_64 Linux desktop, run EDCB directly with bundled Wine and Japanese fonts:

```sh
nix run .#edcb-wine
nix run .#edcb-wine -- scan-gr
nix run .#edcb-wine -- scan-bs
nix run .#edcb-wine -- capture
nix run .#edcb-wine -- --backend-host tuner.example --backend-port 40772
```

An X11 display (or XWayland) is required. State defaults to
`~/.local/share/edcb-wine` (respects `XDG_DATA_HOME`); use `--state-dir` to change
it. The first run initializes configuration, recordings and an isolated Wine
prefix. Explicit backend choices persist. EMWUI is at
`http://localhost:5510/EMWUI/`. Use `--help` for commands and options.
If your Nix configuration does not permit the unfree bundle, run
`NIXPKGS_ALLOW_UNFREE=1 nix run --impure .#edcb-wine`.

`nixosModules.edcb-wine` (also included in the default module) provides an
optional x86_64 Linux service with EDCB 260921, BonDriver_mirakc, EMWUI and an
Xvfb/Openbox desktop. Import the package overlay and module, then enable it:

```nix
services.edcb-wine = {
  enable = true;
  backend.host = "localhost"; # Mirakurun or mirakc
  backend.port = 40772;
};
```

VNC listens on `127.0.0.1:5900`; forward it with SSH. EMWUI is at
`http://HOST:5510/EMWUI/`. Set `openFirewall = true` to open EDCB's ports.
The mixed binary bundle is conservatively marked unfree; permit `edcb-wine`
in the consumer's Nixpkgs policy. Program upgrades preserve user configuration,
channel scans, reservations and history. See [packaging and validation](docs/edcb-wine-packaging.md)
for storage options and runtime acceptance limits.

## Consumer overrides

Recorders accept normal `libaribb25` as a package argument. A consumer can
replace that dependency with its own package without changing this repository:

```nix
final: prev: {
  recisdb = prev.recisdb.override { libaribb25 = final.myAribLibrary; };
}
```

Apply consumer overlays after the jodtv-packages overlay. Other applications retain their
normal dependencies. Credentials, private variants and deployment configuration
belong to the consumer repository and must never be imported here.

## Validation

```sh
nix build --no-link .#checks.x86_64-linux.dependency-injection \
  .#checks.x86_64-linux.dtv
nix build --no-link .#recisdb
```

Checks cover recorder dependency injection and NixOS
module composition, including the host kernel used for tuner builds. Real Linux
package builds and runtime/device acceptance are separate from evaluation.

Package versions and patches were extracted without importing deployment
repository history. Upstream package licenses continue to apply; do not infer
one license for the bundled upstream projects from this repository.

Some pinned projects do not provide a license grant and are marked unfree; consumers must explicitly permit them in their
own nixpkgs configuration. A public Git repository alone is not a license.

## Unified configuration

Import `nixosModules.default` (overlay and modules), or import
`nixosModules.packages` and `nixosModules.dtv` explicitly. Configure `dtv.tuners`
and `dtv.channels` once; the module generates the Mirakurun configuration and
installs the tools and local drivers selected by each tuner.

Local tuner drivers are `a865r`, `magicvision`, `pt3`, `px4`, `siano`, `tbs6812` and generic `dvb`.
Use `mode = []` for a hardware-only declaration. Capturing entries specify a
name (optional), broadcast modes and device. `command` supports an explicit argument list.
`hiraku` connects to a remote Hiraku agent; `remote` connects to a remote
Mirakurun. Remote sources do not install local drivers or enable a local agent.
Each entry supports `enable`, additional `packages` and native tuner `settings`.
Local capture options include `b25`, `b61`, `lnb`, `strip`, `args` and `argsBS4K`.
`lnb = true` requests 15V LNB power for local BS/CS/BS4K capture (`--lnb 15v`). It defaults to `false` (voltage unset); GR-only tuners and explicit command overrides are unaffected.
`dtv.packages` supplies replaceable recorder, Hiraku and conversion tools and
respects consumer overlays. Enable `dtv.hirakud.enable` to serve local tuners
through Hiraku. Local entries are exported by default; `serve.enable = false`
excludes an entry, while `serve.mode` and `serve.modeBS4K` select its mode names.
Tuner declarations alone do not enable Hirakud or Mirakurun.

Mirakurun listen supports port, unixSocket and ipv6. EPGStation listen supports
its HTTP and Socket.IO ports. The module does not expose an arbitrary bind address for these applications. Hiraku listen is its native address:port string. Service-specific
settings, credentials, storage and database options remain available through
the underlying NixOS service modules.

Compact `{ driver = "pt3"; }` expands to `PT3-T1/T2/S1/S2` with
two GR and two BS/CS inputs. Further compact PT3 cards continue with T3/T4/S3/S4 and increment
the device offset automatically. Explicit `name` and `deviceOffset`
override those defaults. Supplying `mode` creates one entry without expansion;
`mode = []` registers only hardware. Other drivers require explicit `mode`.

## mAgicVISION: XZ, torne and PIX-DT295

`magicvision` builds the [public driver](https://github.com/makeding/mAgicVISION)
against the consuming `boot.kernelPackages`. `magicvision-firmware` extracts
only `firmware.bin` from a pinned [firmware release](https://github.com/makeding/mAgicVISION/releases);
no private firmware source or Debian installation script is used. Allow the
unfree `magicvision` (which embeds firmware) and `magicvision-firmware` packages
in your Nixpkgs policy. `nix build .#magicvision` uses the default Nixpkgs kernel.
The daily updater pins the driver tag and firmware asset from the same latest full release.

Each physical device has one frontend; XZ and DT295 switch between GR and BS/CS.

```nix
dtv.tuners = [
  { name = "mAgicVISION XZ"; driver = "magicvision"; device = "/dev/dvb/xz0/frontend0"; mode = [ "GR" "BS" "CS" ]; }
  { name = "mAgicVISION torne"; driver = "magicvision"; device = "/dev/dvb/torne0/frontend0"; mode = [ "GR" ]; }
  { name = "mAgicVISION DT295"; driver = "magicvision"; device = "/dev/dvb/dt2950/frontend0"; mode = [ "GR" "BS" "CS" ]; }
];
dtv.card.enable = true; # Optional PC/SC service for the virtual CCID readers.
```

The module loads `dummy_hcd`, `magicvision_ccid` and `magicvision_usb`, installs
upstream numbered DVB aliases, and adds the virtual reader identity to the system
libccid metadata. `dtv.magicvision.ccidControllers` defaults to the number of
enabled mAgicVISION entries (three above); increase it if more physical readers
are connected. `mode = []` registers hardware without creating a capture tuner.
`dtv.magicvision.firmware` can override the firmware package, which must provide
`lib/firmware/magicvision/firmware.bin`. The libusb IFD is not installed alongside
the kernel owner. Installation does not force a USB reset or restart consumers.

## PX4 / PX-MLT / e-Better

[`tsukumijima/px4_drv`](https://github.com/tsukumijima/px4_drv) v0.7.0 is
available as `px4-drv`. Nix builds the module for the selected kernel without DKMS: `nix build .#px4-drv` targets the default Nixpkgs kernel.
The DTV module builds the same package against `boot.kernelPackages` and
installs the bundled firmware and udev rules for all supported device families.
Allow the unfree `px4-drv` package in your Nixpkgs policy.

```nix
dtv.mirakurun.enable = true;
dtv.tuners = [
  { driver = "px4"; mode = [ "BS" "CS" ]; device = "/dev/px4video0"; }
  { driver = "px4"; mode = [ "BS" "CS" ]; device = "/dev/px4video1"; }
  { driver = "px4"; mode = [ "GR" ]; device = "/dev/px4video2"; }
  { driver = "px4"; mode = [ "GR" ]; device = "/dev/px4video3"; }
];
```

This example fits models such as PX-W3U4 / PX-W3PE4. Specify each receiver's
actual `device` and supported `mode` for your model and connection order.
Use the same `driver = "px4"` for PX-MLT (`/dev/pxmlt5video*`,
`/dev/pxmlt8video*`), e-Better (`/dev/isdb2056video*`, `/dev/isdb6014video*`,
`/dev/isdbt2071video*`), PX-M1UR (`/dev/pxm1urvideo*`) and
PX-S1UR (`/dev/pxs1urvideo*`). Mirakurun and Hirakud share the recisdb capture
path. Built-in card readers require a separate PC/SC plugin; external readers
use the existing `dtv.card` configuration. Consult the
[upstream recisdb tuning limitation](https://github.com/tsukumijima/px4_drv#対応デバイス)
for CATV reception with PX-M1UR / DTV02(A)-1T1S-U.

## A865R

The A865R driver creates a standard DVB frontend and is captured with recisdb.
Nix downloads the pinned Windows installer from the `makeding/a865r` initial
release, extracts only `AVer857BDA.sys`, and verifies its SHA-256. The installer
is never executed. Allow the unfree `a865r-firmware` package in your Nixpkgs
policy. Override `dtv.a865r.firmware` to supply another SYS or raw FW. Vendor
binaries are not committed to this source repository.

```nix
dtv.mirakurun.enable = true;
dtv.tuners = [{
  driver = "a865r";
  mode = [ "GR" ];
  device = "/dev/dvb/adapter0/frontend0";
}];
```

For cross-machine reuse, pass `A.config.dtv.exports.hirakuTuners` to
`lib.mkHirakuTuners { tuners = ...; address = ...; secret = ...; }`, or pass
`A.config.dtv.exports.mirakurunTuners` to `lib.mkRemoteTuners` with `host`.
Copy `A.config.dtv.exports.channels` to the consumer's `dtv.channels`.
The exported descriptions contain no device paths or credentials.

Smart-card readers are optional and independent of recorder decoding flags.
`dtv.card.enable = true` enables PC/SC, CCID and pcsc-tools. Add
`dtv.card.rw5100Support = true` for the RW5100 plugin and USB permissions.
`dtv.card.plugins` accepts additional plugins; existing package overlays remain effective.

## Samples

See [samples](samples/README.en.md) for the three-service setup and split capture/frontend configurations.

## Selecting upstream packages

HonomiTV and the EPGStation fork remain the defaults. Select
`pkgs.konomitv` (tsukumijima/KonomiTV) and `pkgs.epgstation-upstream`
(l3tnun/EPGStation) explicitly to use the original projects.
`pkgs.epgstation` continues to refer to `pkgs.epgstation-h`.

```nix
{ pkgs, ... }: {
  services.honomitv.package = pkgs.konomitv;
  dtv.epgstation.package = pkgs.epgstation-upstream;
  # Without dtv:
  # services.epgstation.package = pkgs.epgstation-upstream;
}
```

Use the existing service modules and settings. KonomiTV has an independent
upstream source pin and Python 3.13 / uv lock. Shared packaging adapts Nix tool
paths, writable state and direct HTTP serving; it does not import fork feature
patches. TLS termination belongs to the consumer. Upstream EPGStation does not
support the fork-only `epgUpdaterMode = "external"` setting. Selecting a package
does not migrate databases or configuration between variants.

## HonomiTV configuration

`services.honomitv.settings` and `encoder` seed `config.yaml` only when it does not
exist. Changes saved by HonomiTV survive restarts and NixOS rebuilds. After the
first start, edit the application configuration directly. Nix still manages
firewall ports, directory access and service dependencies; keep their settings
aligned if you change ports or storage paths in the application.

## recisdb capture contract

All local tuners (PT3/PX4/mAgicVISION/A865R/TBS6812/Siano/DVB) use
`dtv.packages.recisdb`. The public recorder package is recisdb; selecting an
unpublished package attribute or configuration option fails Nix evaluation.
Custom `args` and `argsBS4K` must use recisdb options; explicit `command` values
remain caller-owned. The generated adapter prefixes numeric terrestrial channels
with `T`; BS/CS/C-prefixed channels pass through unchanged. Both Mirakurun and
Hirakud use this adapter. Decoding and stripping stay enabled by default;
`b25 = false` and `strip = false` generate `--no-decode` and `--no-strip`.
Numeric DVB device IDs map to `/dev/dvb/adapterN/frontend0`; device paths pass
through unchanged. BS4K adds `--b61` and passes `argsBS4K` (including `--cas-proxy`).

The package enables `bg-runtime` and Linux `dvb` support; B61 is disabled by default.
Use `recisdb.override { withB61 = true; libaribb61 = myB61Library; }` to supply an
external B61 library for BS4K decoding. For B25 CAS proxy support, also pass a
`libaribb25` built with `libaribb25.override { libaribb61 = myB61Library; }`.
Nix supplies the default `libaribb25` automatically; use
`recisdb.override { libaribb25 = myB25Library; }` to replace it. The replacement
must provide the upstream B25 ABI, including SIMD support.
The upstream prioritized-card-reader extension is disabled; `--card` selection
is therefore unavailable. Private library implementations remain consumer-owned.

Mirakurun tuners using the generic `driver = "dvb"` use `recisdb session` for
standard DVBv5 channels. A channel change keeps the frontend open, recreates the
demux/reader and per-channel decoder state, and avoids restarting recisdb.
Explicit `command` tuners, non-DVB capture, and Hirakud recording modes keep the
one-shot `recisdb tune` path. BS4K keeps its existing `commandBS4K`/B61 path.

## libaribb61

`libaribb61` is an independent streaming MMT/TLV ACAS descrambler library,
whose package definition remains in the overlay. The unavailable source is excluded
from the normal package list and automatic updates. It installs
`aribb61/arib_std_b61.h`, the shared library and `libaribb61.pc` for pkg-config
consumers. Its C API resembles B25 but is
not ABI compatible. `recisdb` links this library for `--b61`. The library can be
replaced by a consumer overlay:

```nix
final: prev: {
  recisdb = prev.recisdb.override { withB61 = true; libaribb61 = final.myB61Library; };
}
```

The build runs the upstream core/C API tests and an installed C API consumer;
card/proxy and real broadcast descrambling require separate runtime verification.

For each TBS6812 physical tuner, `mode` must select either `[ "GR" ]` or a
subset of `[ "BS" "CS" "BS4K" ]`. Mixing GR with satellite modes is rejected.
The two tuners can select different modes independently.
