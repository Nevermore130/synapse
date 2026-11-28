#!/usr/bin/env python3
"""Gives every part of this fork its own name, Synapse.

    scripts/fork/rebrand.py            rename in place
    scripts/fork/rebrand.py --check    list what would change, and fail if anything would

Run it again after merging upstream: text that already carries the fork's name is left alone.

What changes
    The upstream name as a word of its own, and as a part of a name joined with "-", "." or "/":
    Poki Setup, poki-mcp, nz.zheha.poki, poki://, bin/poki, poki.hello/1.
    The names people type or read: POKI_… settings, the MCP tool names, PokiSetup, PokiMCP.
    Links to the project's own repository.

What stays
    Identifiers in code: PokiCore, pokiScreen, poki_launcher, the `poki` case of an enum, a `poki`
    property. Nobody using Synapse sees them, and renaming them makes every merge from upstream
    conflict. Some of them are also what the app wrote into its saved conversations.
    What is upstream's: its record of its own work (UPSTREAM_RECORDS), its other repositories,
    branches and addresses, and links to its issues and pull requests (UPSTREAM_OWNED).
    The fork's own documents (FORK_DOCUMENTS), which name Poki on purpose.
"""
import re
import subprocess
import sys
from pathlib import Path

REPOSITORY = Path(__file__).resolve().parents[2]

FORK_REPOSITORY = "Nevermore130/synapse"
APP_IDENTIFIER = "com.jettzhang.synapse"

UPSTREAM_RECORDS = re.compile(
    r"(^|/)CHANGELOG[^/]*\.md$"
    r"|^HANDOFF\.md$|^docs/HANDOFF-standalone\.md$|(^|/)NOTE-FOR-[^/]*\.md$"
    r"|^agent/(SOURCES|THIRD_PARTY_NOTICES)\.md$"
    r"|^third_party/|^docs/licenses/|^LICENSE$|^\.gitmodules$"
)

FORK_DOCUMENTS = re.compile(
    r"^(README|AGENTS|BRAND|THIRD_PARTY_NOTICES)\.md$|^docs/images/NOTICE\.md$|^scripts/fork/"
)

# In these files a lowercase `poki` can be a variable, a property or a case of an enum, so only
# the shapes listed in NAMES change. Everywhere else it is a word, and WORDS changes it too.
CODE = re.compile(r"\.(swift|mjs|cjs|js|ts|tsx|rs|py|m|h|c|xcstrings|pbxproj|xcscheme|patch)$")

UPSTREAM_OWNED = re.compile(
    r"github\.com/JosssphZhou/poki/(?:issues|pull)/\d+[^\s)\"'>\]]*"
    r"|github\.com/JosssphZhou/poki/commit/[0-9a-f]+"
    r"|ZhehanZhang/poki-remote|poki-remote patch"
    r"|poki/ios-integration"
    r"|(?:[A-Za-z0-9]+/)?poki-for-(?:linux|windows)"
    r"|poki\.bot"
    r"|hello poki"  # what the typing tests type; the input method turns it into "hellopo ki"
)

# Where a name starts: not in the middle of a longer word. A name also starts straight after a line
# break written as \n in a string, after a percent-encoded character in a link, and after a prefix
# another program puts in front (an MCP client's mcp__, simctl's SIMCTL_CHILD_).
WORD_START = r"(?:(?<![A-Za-z0-9_])|(?<=\\n)|(?<=%[0-9A-F]{2})|(?<=mcp__)|(?<=SIMCTL_CHILD_))"
WORD_END = r"(?![A-Za-z0-9_])"
COMMAND_START = r"(?<![A-Za-z0-9_.-])"

SCHEMAS = "hello|update|model-key|signing-identity|agent-backup|agent-debug|install-diagnostics|install-steps"
COMMAND_WORDS = (
    r"login|status|update|imessage|telegram|entry|installation|user takeover|typing stopped"
    r"|link removed|--|\$\{|[\"']"
)

NAMES = [(re.compile(pattern), replacement) for pattern, replacement in [
    # The app's identifier, plain and inside a regular expression.
    (r"nz\.zheha\.poki", APP_IDENTIFIER),
    (r"nz\\\.zheha\\\.poki", APP_IDENTIFIER.replace(".", r"\\.")),
    # The project's own repository, plain and inside a regular expression.
    (r"JosssphZhou/poki(?![A-Za-z0-9_-])", FORK_REPOSITORY),
    (r"JosssphZhou\\/poki(?![A-Za-z0-9_-])", FORK_REPOSITORY.replace("/", r"\\/")),
    # Products, targets and the folders they keep on a Mac or an iPhone.
    (WORD_START + r"Poki(Widgets|Tunnel|Tests|External|Local|Setup)", r"Synapse\1"),
    (WORD_START + r"Poki(MCP|Install|Runner)" + WORD_END, r"Synapse\1"),
    (WORD_START + r"Poki" + WORD_END, "Synapse"),
    (WORD_START + r"POKI" + WORD_END, "SYNAPSE"),
    # Settings read from the environment and from Xcode's build settings.
    (WORD_START + r"POKI_(?=[A-Z0-9])", "SYNAPSE_"),
    # The link the iPhone app opens with.
    (r"poki://", "synapse://"),
    (r"poki:\\/\\/", r"synapse:\\/\\/"),
    # Tools a model calls.
    (WORD_START + r"(ask|open)_poki(?![A-Za-z0-9])", r"\1_synapse"),
    (WORD_START + r"poki_mcp_status" + WORD_END, "synapse_mcp_status"),
    # Names joined with a hyphen: packages, programs, files, folders, headers.
    (WORD_START + r"poki(?=-)", "synapse"),
    (r"(?<=[A-Za-z0-9]-)poki" + WORD_END, "synapse"),
    # Names joined with a dot: identifiers of test apps, schemas of the files the parts exchange,
    # labels of queues.
    (r"(?<=test\.|ocal\.|stom\.|mple\.)poki" + WORD_END, "synapse"),
    (WORD_START + r"poki\.(?=(?:" + SCHEMAS + r")[/ ])", "synapse."),
    (r'(?<=")poki\.(?=[a-z])', "synapse."),
    (r'(?<="home\.)poki(?=")', "synapse"),
    # The command and its file.
    (WORD_START + r"poki\.mjs" + WORD_END, "synapse.mjs"),
    (r"(?<=bin/)poki(?![A-Za-z0-9_.-])", "synapse"),
    (COMMAND_START + r"poki(?= (?:" + COMMAND_WORDS + r"))", "synapse"),
    (r"(?<=--transport http )poki" + WORD_END, "synapse"),
    (r"(?<=[(\s]/)poki(?=/[a-z]*[.)])", "synapse"),
    # What the parts say to each other and to a model.
    (r"poki/request_id", "synapse/request_id"),
    (r"((?:SCOPE|scope)\s*[:=]\s*)(['\"])poki\2", r"\1\2synapse\2"),
    (r'(?<=domain: ")poki(?=")', "synapse"),
    (r'(?<=")poki(?=: [A-Z])', "synapse"),
]]

WORDS = [(re.compile(r"(?<![A-Za-z0-9_.])poki" + WORD_END), "synapse")]


def main():
    check_only = "--check" in sys.argv[1:]
    stale = [path for path in tracked_files() if rebrand_file(path, check_only)]
    for path in stale:
        print(path)
    if check_only and stale:
        sys.exit(f"{len(stale)} files still carry the upstream name")


def tracked_files():
    listing = subprocess.run(
        ["git", "ls-files", "-z"], cwd=REPOSITORY, check=True, capture_output=True, text=True,
    ).stdout
    return [
        path for path in listing.split("\0")
        if path and not UPSTREAM_RECORDS.search(path) and not FORK_DOCUMENTS.search(path)
    ]


def rebrand_file(path, check_only):
    """Whether the file's name or text changes."""
    renamed_path = rebrand(path, NAMES)
    text = read_text(REPOSITORY / path)
    renamed_text = rebrand_text(path, text) if text is not None else None
    if renamed_path == path and renamed_text == text:
        return False
    if not check_only:
        if renamed_text != text:
            (REPOSITORY / path).write_text(renamed_text, encoding="utf-8")
        if renamed_path != path:
            move(path, renamed_path)
    return True


def rebrand_text(path, text):
    if path.endswith(".patch"):
        return rebrand_added_lines(text)
    return rebrand(text, NAMES if CODE.search(path) else NAMES + WORDS)


def rebrand_added_lines(patch):
    """A patch has to keep matching the code it is applied to, so only the lines it adds change."""
    return "".join(
        rebrand(line, NAMES) if line.startswith("+") and not line.startswith("+++") else line
        for line in patch.splitlines(keepends=True)
    )


def rebrand(text, renames):
    kept = []

    def set_aside(match):
        kept.append(match.group(0))
        return f"\0{len(kept) - 1}\0"

    text = UPSTREAM_OWNED.sub(set_aside, text)
    for pattern, replacement in renames:
        text = pattern.sub(replacement, text)
    return re.sub(r"\0(\d+)\0", lambda match: kept[int(match.group(1))], text)


def read_text(file):
    """The file's text, or None for a picture, a font, another binary file or a submodule."""
    if not file.is_file():
        return None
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
