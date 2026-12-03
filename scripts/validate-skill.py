#!/usr/bin/env python3
"""Validate a Tessera SKILL.md: frontmatter, description length, required sections."""
import re
import sys
from pathlib import Path

REQUIRED_SECTIONS = [
    "Routing table",
    "Non negotiable authorities",
    "Build pipeline",
    "Repair pipeline",
    "Degradation",
    "Credit",
    "Red lines",
]

MAX_DESCRIPTION = 60
SPEC_MAX_DESCRIPTION = 1024
SPEC_MAX_NAME = 64
SPEC_MAX_BODY_LINES = 500
SPEC_MAX_COMPATIBILITY = 500
NAME_RE = re.compile(r"^[a-z0-9]+(?:-[a-z0-9]+)*$")


def split_frontmatter(text):
    if not text.startswith("---"):
        return None, text
    end = text.find("\n---", 3)
    if end == -1:
        return None, text
    return text[3:end], text[end + 4 :]


def parse_simple_yaml(block):
    """Parse top level scalars only. Enough for frontmatter checks, no dependency."""
    data = {}
    for raw in block.splitlines():
        line = raw.rstrip()
        if not line or line.startswith("#") or line.startswith(" "):
            continue
        if ":" not in line:
            continue
        key, _, value = line.partition(":")
        data[key.strip()] = value.strip().strip('"').strip("'")
    return data


def main(argv):
    if len(argv) != 2:
        print("usage: validate-skill.py <path to SKILL.md>")
        return 2

    path = Path(argv[1]).expanduser().resolve()
    if not path.is_file():
        print(f"FAIL: not a file: {path}")
        return 1

    text = path.read_text(encoding="utf-8")
    front, body = split_frontmatter(text)
    errors = []

    if front is None:
        errors.append("missing YAML frontmatter delimited by --- lines")
        meta = {}
    else:
        meta = parse_simple_yaml(front)

    for key in ("name", "description", "version"):
        if not meta.get(key):
            errors.append(f"frontmatter missing required key: {key}")

    name = meta.get("name", "")
    if name:
        if len(name) > SPEC_MAX_NAME:
            errors.append(f"name is {len(name)} chars, spec limit is {SPEC_MAX_NAME}")
        if not NAME_RE.match(name):
            errors.append(f"name '{name}' breaks the spec pattern: lowercase, digits, hyphens, no edge or double hyphen")
        if name != path.parent.name:
            # A repo can hold the skill at its root under any clone directory
            # name. The spec rule matters for the installed layout, which
            # installers create as <skills>/<name>/. Skip the check at a repo
            # root so a fresh clone still validates.
            if (path.parent / ".git").exists():
                print(f"note: parent directory is a repo root, name match not enforced here")
            else:
                errors.append(f"name '{name}' must match parent directory '{path.parent.name}'")

    compat = meta.get("compatibility", "")
    if len(compat) > SPEC_MAX_COMPATIBILITY:
        errors.append(f"compatibility is {len(compat)} chars, spec limit is {SPEC_MAX_COMPATIBILITY}")

    body_lines = len([l for l in body.strip().splitlines() if l.strip()])
    if body_lines > SPEC_MAX_BODY_LINES:
        errors.append(f"body is {body_lines} lines, spec recommends at most {SPEC_MAX_BODY_LINES}")

    desc = meta.get("description", "")
    if desc and len(desc) > MAX_DESCRIPTION:
        errors.append(f"description is {len(desc)} chars, limit is {MAX_DESCRIPTION}")

    if meta.get("description", "").strip().lower() in {"creative", "productivity"}:
        errors.append("description must not be a category name")

    version = meta.get("version", "")
    if version and not re.fullmatch(r"\d+\.\d+\.\d+", version):
        errors.append(f"version must be semver like 1.4.0, found '{version}'")

    for section in REQUIRED_SECTIONS:
        if not re.search(rf"^#+\s+{re.escape(section)}", body, re.MULTILINE | re.IGNORECASE):
            errors.append(f"missing section: {section}")

    banned = "\u2014"
    if banned in text:
        errors.append("em dash found, this project forbids it")

    if errors:
        print(f"FAIL: {len(errors)} problem(s) in {path}")
        for e in errors:
            print(f"  - {e}")
        return 1

    print(f"OK: {path} ({len(text)} chars, description {len(desc)} chars)")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
