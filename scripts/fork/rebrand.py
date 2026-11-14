#!/usr/bin/env python3
"""Gives the iPhone app and its engine this fork's name and identifiers.

    scripts/fork/rebrand.py            rename in place
    scripts/fork/rebrand.py --check    list what would change, and fail if anything would

Run it again after merging upstream: text that already carries the fork's name is left alone.
Only the upstream name as a whole word changes; compound identifiers (PokiCore, pokiScreen,
poki_launcher) stay until the engine itself is renamed.
"""
import re
import subprocess
import sys
from pathlib import Path

REPOSITORY = Path(__file__).resolve().parents[2]

REBRANDED_TREES = [
    "native/ios-app",
    "native/ios",
    "native/ios-gym",
    "native/launcher",
    "desktop/core",
]

UNTOUCHED_FILES = re.compile(r"(^|/)CHANGELOG[^/]*\.md$|\.patch$|(^|/)Cargo\.lock$")

WORD_START = r"(?<![A-Za-z0-9_])"
WORD_END = r"(?![A-Za-z0-9_])"

RENAMES = [
    (re.compile(r"nz\.zheha\.poki"), "com.jettzhang.synapse"),
    (re.compile(WORD_START + r"Poki(Widgets|Tunnel|Tests|External|Local)"), r"Synapse\1"),
    (re.compile(WORD_START + r"Poki" + WORD_END), "Synapse"),
    (re.compile(r"poki://"), "synapse://"),
    (re.compile(WORD_START + r"(ask|open)_poki" + r"(?![A-Za-z0-9])"), r"\1_synapse"),
    (re.compile(WORD_START + r"poki-log\.txt"), "synapse-log.txt"),
]


def main():
    check_only = "--check" in sys.argv[1:]
    stale = [path for path in tracked_files() if rebrand_file(path, check_only)]
    for path in stale:
        print(path)
    if check_only and stale:
        sys.exit(f"{len(stale)} files still carry the upstream name")


def tracked_files():
    listing = subprocess.run(
        ["git", "ls-files", "-z", "--", *REBRANDED_TREES],
        cwd=REPOSITORY, check=True, capture_output=True, text=True,
    ).stdout
    return [path for path in listing.split("\0") if path and not UNTOUCHED_FILES.search(path)]


def rebrand_file(path, check_only):
    """Whether the file's name or text changes."""
    renamed_path = rebrand(path)
    text = read_text(REPOSITORY / path)
    renamed_text = rebrand(text) if text is not None else None
    if renamed_path == path and renamed_text == text:
        return False
    if not check_only:
        if renamed_text != text:
            (REPOSITORY / path).write_text(renamed_text, encoding="utf-8")
        if renamed_path != path:
            move(path, renamed_path)
    return True


def rebrand(text):
    for pattern, replacement in RENAMES:
        text = pattern.sub(replacement, text)
    return text


def read_text(file):
    """The file's text, or None for a picture, font or other binary file."""
    data = file.read_bytes()
    if b"\0" in data:
        return None
    try:
        return data.decode("utf-8")
    except UnicodeDecodeError:
        return None


def move(path, renamed_path):
    (REPOSITORY / renamed_path).parent.mkdir(parents=True, exist_ok=True)
    subprocess.run(["git", "mv", path, renamed_path], cwd=REPOSITORY, check=True)


if __name__ == "__main__":
    main()
