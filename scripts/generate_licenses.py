"""Generate the offline license list from Xcode's pinned Git revisions."""
import argparse
import json
from pathlib import Path
import subprocess

ROOT = Path(__file__).resolve().parents[1]
LOCK = ROOT / "SKANMerge.xcodeproj/project.xcworkspace/xcshareddata/swiftpm/Package.resolved"
OUTPUT = ROOT / "SKANMerge/Features/Licenses/licenses.json"
# Confirm license type and filename when adding a package or changing its revision.
PACKAGES = {"opensourcelicensesview": ("OpenSourceLicenses", "MIT", "LICENSE")}


def metadata(pin):
    identity = pin["identity"]
    if identity not in PACKAGES:
        raise ValueError(f"Review license metadata for {identity} before generating")
    name, license_name, filename = PACKAGES[identity]
    state = pin["state"]
    return dict(id=identity, name=name, version=state.get("version") or state["revision"][:12],
                repositoryURL=pin["location"].removesuffix(".git"),
                licenseName=license_name, licenseFileName=filename)


def generate(pins, checkouts):
    entries = []
    for pin in sorted(pins, key=lambda item: item["identity"]):
        entry = metadata(pin)
        checkout = checkouts / entry["repositoryURL"].rsplit("/", 1)[-1]
        revision = pin["state"]["revision"]
        text = subprocess.check_output(
            ["git", "show", f"{revision}:{entry['licenseFileName']}"], cwd=checkout
        ).decode("utf-8")
        if not text.strip():
            raise ValueError(f"Empty license for {entry['id']}")
        entries.append(dict(entry, licenseText=text))
    return json.dumps(entries, ensure_ascii=False, indent=2) + "\n"


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("checkouts", type=Path)
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args()
    content = generate(json.loads(LOCK.read_text(encoding="utf-8"))["pins"], args.checkouts)
    if args.check:
        if not OUTPUT.exists() or OUTPUT.read_text(encoding="utf-8") != content:
            parser.error("Regenerate licenses.json without --check")
    else:
        OUTPUT.write_text(content, encoding="utf-8")
