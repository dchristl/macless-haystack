#!/usr/bin/env python3

import re
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
VERSION_PATTERN = re.compile(r"[0-9]+\.[0-9]+\.[0-9]+(?:[-+][0-9A-Za-z.-]+)?")


def replace_once(path: Path, pattern: str, replacement: str) -> None:
    content = path.read_text()
    updated, count = re.subn(pattern, replacement, content, count=1, flags=re.MULTILINE)
    if count != 1:
        raise RuntimeError(f"Expected exactly one version entry in {path}")
    path.write_text(updated)


def main() -> None:
    version = (ROOT / "version").read_text().strip()
    if not VERSION_PATTERN.fullmatch(version):
        raise ValueError(f"Invalid version in {ROOT / 'version'}: {version}")

    replace_once(
        ROOT / "macless_haystack/pubspec.yaml",
        r"^version:\s*\S+$",
        f"version: {version}",
    )
    replace_once(
        ROOT / "macless_haystack/lib/build_info.dart",
        r"(defaultValue:\s*')[^']+(')",
        rf"\g<1>{version}\g<2>",
    )
    print(f"Synchronized application version to {version}")


if __name__ == "__main__":
    main()
