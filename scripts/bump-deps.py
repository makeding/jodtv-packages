#!/usr/bin/env python3
"""Update this flake's packaged sources and dependency hashes with nix-update."""
import argparse
import json
import os
import platform
from pathlib import Path
import re
import shlex
import shutil
import subprocess
import sys
import tomllib
from urllib.parse import quote, urlencode, urlsplit

ROOT = Path(__file__).resolve().parent.parent
# These track release tags; other packages track their default branch.
RELEASES = {"mirakc", "qsvencc", "psisimux", "tsreadex", "amatsukaze", "nvencc"}
SUBPACKAGES = {"honomitv": "frontend", "konomitv": "frontend",
               "epgstation-h": "clientDir", "epgstation-upstream": "clientDir",
               "nvencc": "sourceBuild"}
ALIASES = {"epgstation": "epgstation-h"}
# A865R has a verified extracted SYS checksum; mAgicVISION pins its public source and FW release together.
EXCLUDED = {"a865r-firmware", "magicvision", "magicvision-firmware", "ffmpeg-libaribtlv", "edcb-wine", "px4-drv", "libaribb61"}
MANIFESTS = {
    "epgstation-h": ("package.json", "json"),
    "epgstation-upstream": ("package.json", "json"),
    "konomitv": ("server/pyproject.toml", "project"),
    "honomitv": ("server/pyproject.toml", "project"),
    "mirakurun": ("package.json", "json"),
    "recisdb": ("recisdb-rs/Cargo.toml", "package"),
    "mirakc-arib": ("CMakeLists.txt", "mirakc-arib"),
    **{name: ("CMakeLists.txt", "cmake") for name in
       ("libaribb25", "libaribb61", "libaribtlv", "librw5100", "pcsc-rw5100")},
    "tsreplace": ("app/rgy_version.h", "header"),
    "tbs6812-drv": ("dkms.conf", "dkms"),
}


def native_system():
    machine = {"arm64": "aarch64", "AMD64": "x86_64"}.get(platform.machine(), platform.machine())
    return f"{machine}-{platform.system().lower()}"


def fetch(url):
    # Use the host's TLS-verified curl, including its normal CA/keychain support.
    command = ["curl", "--fail", "--silent", "--show-error", "--location",
               "--max-time", "60"]
    headers = None
    if (urlsplit(url).scheme == "https" and urlsplit(url).netloc == "api.github.com"
            and (token := os.environ.get("GITHUB_TOKEN"))):
        # Keep credentials out of argv and CalledProcessError diagnostics.
        command += ["--header", "@-"]
        headers = f"Authorization: Bearer {token}\n"
    return subprocess.run(
        [*command, url], input=headers, check=True, stdout=subprocess.PIPE, text=True,
    ).stdout


def manifest_version(contents, kind):
    if kind == "json":
        version = json.loads(contents)["version"]
    elif kind in ("project", "package"):
        version = tomllib.loads(contents)[kind]["version"]
    else:
        patterns = {
            "dkms": r'(?m)^PACKAGE_VERSION="([^"]+)"',
            "cmake": r'(?is)\bproject\s*\([^)]*?\bVERSION\s+"?([0-9][0-9A-Za-z.+-]*)',
            "mirakc-arib": r'(?im)^\s*set\s*\(MIRAKC_ARIB_VERSION\s+"([0-9][0-9A-Za-z.+-]*)"',
            "header": r'(?m)^\s*#define\s+VER_STR_FILEVERSION\s+"([^"]+)"',
        }
        match = re.search(patterns[kind], contents)
        if not match:
            raise ValueError(f"Missing {kind} source version")
        version = match[1]
    if not isinstance(version, str) or not re.fullmatch(r"[0-9][0-9A-Za-z.+-]*", version):
        raise ValueError(f"Invalid source version: {version!r}")
    return version


def prepare_branch(name, mode):
    """Resolve an exact commit and its own manifest before writing any edits."""
    package = ROOT / ("kernel-modules/tbs6812-drv.nix" if name == "tbs6812-drv" else f"pkgs/{name}/package.nix")
    original = package.read_text()
    github = re.search(
        r'fetchFromGitHub\s*\{[^}]*?\bowner = "([^"]+)";\s*repo = ("[^"]+"|pname);[^}]*?\}',
        original,
    ) or re.search(r'owner = "([^"]+)";\s*repo = ("[^"]+"|pname);', original)
    archive = re.search(r'https://([^/]+)/([^/]+/[^/]+)/archive/([0-9a-f]{40})\.tar\.gz', original)
    branch = mode.partition("=")[2] if "=" in mode else "HEAD"
    if github:
        repo = re.search(r'pname = "([^"]+)";', original)[1] if github[2] == "pname" else github[2].strip('"')
        repository = f"{github[1]}/{repo}"
        commit = json.loads(fetch(f"https://api.github.com/repos/{repository}/commits/{quote(branch, safe='')}"))
        raw_base = f"https://raw.githubusercontent.com/{repository}"
    elif archive:
        host, repository = archive[1], archive[2]
        query = urlencode({"sha": branch, "limit": 1})
        commit = json.loads(fetch(f"https://{host}/api/v1/repos/{repository}/commits?{query}"))[0]
        raw_base = f"https://{host}/{repository}/raw/commit"
    else:
        raise ValueError(f"No branch source configured for {name}")
    revision = commit["sha"]
    date = commit["commit"]["committer"]["date"][:10]
    if not re.fullmatch(r"[0-9a-f]{40}", revision) or not re.fullmatch(r"\d{4}-\d{2}-\d{2}", date):
        raise ValueError(f"Invalid commit metadata for {name}")
    version = f"unstable-{date}"
    if name in MANIFESTS:
        path, kind = MANIFESTS[name]
        declared = manifest_version(fetch(f"{raw_base}/{revision}/{path}"), kind)
        version = f"{declared}-{version}"
    pname_match = re.search(r'(?m)^\s*pname = "[^"]+";\s*$', original)
    version_start = pname_match.end() if pname_match else 0
    updated_tail, count = re.subn(r'(?m)^(\s*version = ")[^"\n]+(";)',
                                  lambda m: m[1] + version + m[2], original[version_start:], count=1)
    if count != 1:
        raise ValueError(f"Missing version declaration for {name}")
    updated = original[:version_start] + updated_tail
    if github:
        if github[0].lstrip().startswith("fetchFromGitHub"):
            github_block = github[0]
            updated_block, count = re.subn(r'(?m)^(\s*rev = ")[^"\n]+(";)',
                                           lambda m: m[1] + revision + m[2], github_block, count=1)
            if count != 1:
                raise ValueError(f"{name} must pin src.rev independently of version")
            updated = updated.replace(github_block, updated_block, 1)
        else:
            updated, count = re.subn(r'(?m)^(\s*rev = ")[^"\n]+(";)',
                                     lambda m: m[1] + revision + m[2], updated, count=1)
            if count != 1:
                raise ValueError(f"{name} must pin src.rev independently of version")
    else:
        updated = updated.replace(archive[0], archive[0].replace(archive[3], revision), 1)
    print(f"{name}: {version} (commit {revision})", flush=True)
    if name == "tbs6812-drv":
        url = f"https://codeload.github.com/{repository}/tar.gz/{revision}"
        source = json.loads(subprocess.check_output(["nix", "store", "prefetch-file", "--unpack", "--json", url]))
        updated = re.sub(r'hash = "[^"]+";', f'hash = "{source["hash"]}";', updated, count=1)
    if updated != original:
        package.write_text(updated)


def version_mode(name, args):
    return args.version or ("stable" if name in RELEASES else "branch")


def packages():
    return sorted({"tbs6812-drv"} | {p.parent.name for p in (ROOT / "pkgs").glob("*/package.nix")
                                     if p.parent.name not in EXCLUDED})


def commands(names, args):
    for name in names:
        mode = version_mode(name, args)
        if name == "tbs6812-drv":
            yield []
            continue
        attribute = name if args.build else f"legacyPackages.{args.system}.{name}"
        cmd = ["nix-update", attribute, "--flake", "--system", args.system,
               "--version", "skip" if mode.startswith("branch") else mode,
               "--override-filename", f"pkgs/{name}/package.nix"]
        if name in SUBPACKAGES:
            cmd += ["--subpackage", SUBPACKAGES[name]]
        if args.build:
            cmd += ["--build"]
        yield cmd


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("packages", nargs="*", help="package names (also accepts the epgstation alias)")
    parser.add_argument("--all", action="store_true", help="update all supported packages serially")
    parser.add_argument("--list", action="store_true", help="list supported packages")
    parser.add_argument("--dry-run", action="store_true", help="print commands without network access or writes")
    parser.add_argument("--version", help="nix-update version: stable, branch, branch=NAME, skip, or explicit version")
    parser.add_argument("--system", default=native_system(), help="evaluation/build system (default: native host; foreign systems require a matching builder)")
    parser.add_argument("--build", action="store_true", help="also build updated packages; needs a matching builder")
    args = parser.parse_args(argv)
    available = packages()
    if args.list:
        print("\n".join(available))
        return 0
    if args.all and args.packages:
        parser.error("use either package names or --all")
    names = list(dict.fromkeys(ALIASES.get(p, p) for p in args.packages))
    if args.all:
        names = available
    if not names:
        parser.error("specify package names or --all (use --list to inspect)")
    unknown = set(names) - set(available)
    if "tbs6812-drv" in names and (args.build or not version_mode("tbs6812-drv", args).startswith("branch")):
        parser.error("tbs6812-drv supports branch source updates only")
    if unknown:
        parser.error("unsupported packages: " + ", ".join(sorted(unknown)))
    if not re.fullmatch(r"[a-z0-9_]+-(linux|darwin)", args.system):
        parser.error("invalid --system")
    if not args.dry_run and not shutil.which("nix-update"):
        # Use the same pinned updater as CI, preserving arguments as individual words.
        os.chdir(ROOT)
        os.execvp("nix", ["nix", "shell", ".#bump-nix-update", "--command",
                          sys.executable, str(Path(__file__).resolve()), *sys.argv[1:]])
    for name, command in zip(names, commands(names, args)):
        mode = version_mode(name, args)
        if mode.startswith("branch"):
            if args.dry_run:
                print(f"+ resolve {name} {mode} commit and source manifest", flush=True)
            else:
                prepare_branch(name, mode)
        if not command:
            continue
        print("+ " + shlex.join(command), flush=True)
        if args.dry_run:
            continue
        result = subprocess.run(command, cwd=ROOT, check=False)
        if result.returncode:
            print("Update failed; inspect git diff before retrying. Partial edits are preserved.", file=sys.stderr)
            return result.returncode
    return 0


if __name__ == "__main__":
    sys.exit(main())
