"""One-line installer tests: offline, using PATH stubs and a tiny ad-hoc-signed fixture app."""

import hashlib
import os
from pathlib import Path
import plistlib
import shutil
import stat
import subprocess
import tempfile
import unittest


SCRIPT = Path(__file__).resolve().parents[1] / "install.sh"
RELEASES = "https://example.invalid/petscape/releases"
BUNDLE_ID = "io.github.danielcbdev.petscape"

FAKE_CURL = r"""#!/bin/bash
# Serves $FIXTURE/<path below RELEASES> and logs every invocation.
printf '%s\n' "$*" >> "$STUB_LOG/curl.log"
out="" writeout="" url=""
while [ $# -gt 0 ]; do
    case "$1" in
        --output) out="$2"; shift 2 ;;
        --write-out) writeout="$2"; shift 2 ;;
        --proto|--proto-redir|--retry) shift 2 ;;
        -*) shift ;;
        *) url="$1"; shift ;;
    esac
done
path="${url#"$STUB_RELEASES"/}"
if [ "$path" = "latest" ]; then
    [ -n "$writeout" ] && printf '%s/tag/v%s' "$STUB_RELEASES" "$STUB_LATEST"
    exit 0
fi
[ -f "$FIXTURE/$path" ] || { echo "curl: (22) 404 $url" >&2; exit 22; }
cp "$FIXTURE/$path" "$out"
"""


def write_executable(path: Path, content: str) -> None:
    path.write_text(content)
    path.chmod(path.stat().st_mode | stat.S_IXUSR | stat.S_IXGRP | stat.S_IXOTH)


def make_app(root: Path, bundle_id: str = BUNDLE_ID, marker: str = "new") -> Path:
    app = root / "PetScape.app"
    macos = app / "Contents" / "MacOS"
    macos.mkdir(parents=True)
    with open(app / "Contents" / "Info.plist", "wb") as handle:
        plistlib.dump(
            {
                "CFBundleIdentifier": bundle_id,
                "CFBundleExecutable": "PetScape",
                "CFBundlePackageType": "APPL",
                "CFBundleShortVersionString": "9.9.9",
            },
            handle,
        )
    write_executable(macos / "PetScape", f"#!/bin/sh\n# {marker}\nexit 0\n")
    subprocess.run(["codesign", "--force", "--sign", "-", str(app)], check=True, capture_output=True)
    return app


class InstallerTests(unittest.TestCase):
    def setUp(self):
        self.tmp = Path(tempfile.mkdtemp(prefix="petscape-install-test."))
        self.addCleanup(shutil.rmtree, self.tmp, True)
        self.fixture = self.tmp / "fixture"
        self.bin = self.tmp / "bin"
        self.log = self.tmp / "log"
        self.dest = self.tmp / "Applications"
        for folder in (self.fixture, self.bin, self.log):
            folder.mkdir()
        write_executable(self.bin / "curl", FAKE_CURL)
        write_executable(self.bin / "open", '#!/bin/bash\nprintf "%s\\n" "$*" >> "$STUB_LOG/open.log"\n')
        write_executable(self.bin / "pgrep", "#!/bin/bash\nexit 1\n")
        write_executable(self.bin / "pkill", "#!/bin/bash\nexit 0\n")
        self.os_version = "14.0"
        self.publish("9.9.9")

    def publish(self, version: str, build: int = 99, bundle_id: str = BUNDLE_ID, corrupt: bool = False,
                tamper: bool = False) -> None:
        staging = self.tmp / f"stage-{version}"
        payload = staging / f"PetScape-{version}-{build}-universal"
        payload.mkdir(parents=True)
        app = make_app(payload, bundle_id=bundle_id)
        if tamper:
            (app / "Contents" / "MacOS" / "PetScape").write_text("#!/bin/sh\n# tampered\n")
        release = self.fixture / "download" / f"v{version}"
        release.mkdir(parents=True)
        zip_name = f"PetScape-{version}-{build}-universal.zip"
        subprocess.run(
            ["ditto", "-c", "-k", "--keepParent", str(payload), str(release / zip_name)],
            check=True,
        )
        digest = hashlib.sha256((release / zip_name).read_bytes()).hexdigest()
        if corrupt:
            digest = "0" * 64
        (release / "SHA256SUMS").write_text(
            f"{'a' * 64}  PetScape-{version}-{build}-universal.dmg\n{digest}  {zip_name}\n"
        )

    def run_installer(self, *args: str, releases: str = RELEASES, latest: str = "9.9.9"):
        write_executable(self.bin / "sw_vers", f"#!/bin/bash\necho {self.os_version}\n")
        env = {
            **os.environ,
            "PATH": f"{self.bin}:{os.environ['PATH']}",
            "PETSCAPE_RELEASES_URL": releases,
            "STUB_RELEASES": RELEASES,
            "STUB_LATEST": latest,
            "STUB_LOG": str(self.log),
            "FIXTURE": str(self.fixture),
            "TMPDIR": str(self.tmp),
        }
        return subprocess.run(
            ["bash", "-s", "--", "--dir", str(self.dest), *args],
            input=SCRIPT.read_text(),
            env=env,
            capture_output=True,
            text=True,
            errors="replace",
        )

    def installed_marker(self) -> str:
        return (self.dest / "PetScape.app" / "Contents" / "MacOS" / "PetScape").read_text()

    def test_installs_latest_verified_release_and_launches_it(self):
        result = self.run_installer()
        self.assertEqual(result.returncode, 0, result.stderr)
        app = self.dest / "PetScape.app"
        subprocess.run(["codesign", "--verify", "--deep", "--strict", str(app)], check=True)
        self.assertEqual((self.log / "open.log").read_text().strip(), str(app))
        self.assertIn("Installed PetScape 9.9.9", result.stdout)

    def test_every_download_is_https_only(self):
        self.assertEqual(self.run_installer("--no-launch").returncode, 0)
        calls = (self.log / "curl.log").read_text().splitlines()
        self.assertEqual(len(calls), 3)  # latest, SHA256SUMS, ZIP
        for call in calls:
            self.assertIn("--proto =https --proto-redir =https", call)
            self.assertIn("--fail", call)

    def test_no_launch_and_pinned_version_skip_open_and_latest(self):
        self.publish("1.2.3", build=7)
        result = self.run_installer("--version", "v1.2.3", "--no-launch")
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertFalse((self.log / "open.log").exists())
        log = (self.log / "curl.log").read_text()
        self.assertNotIn("/latest", log)
        self.assertIn("PetScape-1.2.3-7-universal.zip", log)

    def test_upgrade_replaces_existing_app(self):
        self.dest.mkdir()
        make_app(self.dest, marker="old")
        self.assertEqual(self.run_installer("--no-launch").returncode, 0)
        self.assertIn("# new", self.installed_marker())

    def test_checksum_mismatch_keeps_existing_app(self):
        self.publish("2.0.0", corrupt=True)
        self.dest.mkdir()
        make_app(self.dest, marker="old")
        result = self.run_installer("--version", "2.0.0", "--no-launch")
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("checksum mismatch", result.stderr)
        self.assertIn("# old", self.installed_marker())

    def test_rejects_wrong_bundle_identifier(self):
        self.publish("2.0.1", bundle_id="com.example.other")
        result = self.run_installer("--version", "2.0.1", "--no-launch")
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("unexpected bundle identifier", result.stderr)
        self.assertFalse((self.dest / "PetScape.app").exists())

    def test_rejects_broken_signature(self):
        self.publish("2.0.2", tamper=True)
        result = self.run_installer("--version", "2.0.2", "--no-launch")
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("code signature check failed", result.stderr)
        self.assertFalse((self.dest / "PetScape.app").exists())

    def test_rejects_missing_zip_and_invalid_versions(self):
        result = self.run_installer("--version", "3.0.0", "--no-launch")
        self.assertNotEqual(result.returncode, 0)
        for bad in ["1.0", "1.0.0-beta", "../1.0.0", "$(id)"]:
            with self.subTest(version=bad):
                result = self.run_installer("--version", bad, "--no-launch")
                self.assertNotEqual(result.returncode, 0)
                self.assertIn("invalid version", result.stderr)

    def test_rejects_non_https_release_url(self):
        result = self.run_installer("--no-launch", releases="http://example.invalid/releases")
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("must use https", result.stderr)
        self.assertFalse((self.log / "curl.log").exists())

    def test_rejects_macos_older_than_14(self):
        self.os_version = "13.6.1"
        result = self.run_installer("--no-launch")
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("macOS 14 or later", result.stderr)

    def test_uninstall_removes_only_the_app(self):
        self.dest.mkdir()
        make_app(self.dest)
        (self.dest / "Other.app").mkdir()
        result = self.run_installer("--uninstall")
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertFalse((self.dest / "PetScape.app").exists())
        self.assertTrue((self.dest / "Other.app").exists())
        self.assertIn("settings and installed character packs were kept", result.stdout)

    def test_script_never_touches_security_settings_or_privileges(self):
        code = "\n".join(
            line for line in SCRIPT.read_text().splitlines() if not line.lstrip().startswith("#")
        )
        for forbidden in ["sudo", "xattr", "spctl", "com.apple.quarantine", "defaults write", "--master-disable"]:
            with self.subTest(forbidden=forbidden):
                self.assertNotIn(forbidden, code)


if __name__ == "__main__":
    unittest.main()
