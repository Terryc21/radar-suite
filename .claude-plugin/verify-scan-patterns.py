#!/usr/bin/env python3
"""verify-scan-patterns.py: no look-around in any skill's Grep pattern.

Why this exists
---------------
The Grep tool's default engine does not support look-around (`(?!`, `(?=`, `(?<=`,
`(?<!`). A pattern that uses it does not fail loudly: the search returns nothing and
exits 0. In a grading skill, zero hits reads as "no findings", so the domain is graded
A on evidence that was never collected.

capstone-radar's Security Basics scan carried `http://(?!localhost|127\\.0\\.0\\.1)`
until 11/26/2026, so cleartext endpoints were never counted. The same defect was found
in sitrep on 08/11/2026 (a Concurrency scan that returned 0 files where 11 existed).

The fix is match-then-filter: a plain pattern that over-matches, then a Read step that
classifies each hit. This script keeps the bug class from coming back.

What it checks, for every `Grep pattern="..."` in skills/**/*.md and radar-suite-core.md:
  1. The pattern contains no look-around.
  2. The pattern compiles as a regular expression (a typo guard; Python's `re` is not
     the Grep tool's engine, so this does NOT prove the Grep engine accepts it).

And for every skill: its single-quoted `description:` has no lone apostrophe, which would
end the YAML string early and leave the skill with no description (hit 11/26/2026).

Run:  python3 .claude-plugin/verify-scan-patterns.py     (exit 0 = pass)
"""
import re
import sys
from pathlib import Path

REPO_ROOT = Path(__file__).resolve().parent.parent
SOURCES = sorted((REPO_ROOT / "skills").rglob("*.md")) + [REPO_ROOT / "radar-suite-core.md"]

PATTERN_RE = re.compile(r'Grep pattern="((?:[^"\\]|\\.)*)"')
LOOKAROUND_RE = re.compile(r"\(\?(?:=|!|<=|<!)")

patterns = []
for f in SOURCES:
    if not f.exists():
        continue
    for lineno, line in enumerate(f.read_text().splitlines(), 1):
        for m in PATTERN_RE.finditer(line):
            patterns.append((f.relative_to(REPO_ROOT), lineno, m.group(1)))

failures = []
if not patterns:
    failures.append("no Grep patterns found: the extractor is broken, not the skills clean")

for path, lineno, pat in patterns:
    if LOOKAROUND_RE.search(pat):
        failures.append(f"look-around (matches nothing under the default engine): {path}:{lineno} {pat}")
    try:
        re.compile(pat)
    except re.error as e:
        failures.append(f"does not compile: {path}:{lineno} {pat} ({e})")

# A single-quoted YAML description ends at the first lone apostrophe ("skill's"). The skill
# then loads with no description and nothing reports it. YAML escapes a quote as ''.
for f in sorted((REPO_ROOT / "skills").glob("*/SKILL.md")):
    for lineno, line in enumerate(f.read_text().splitlines(), 1):
        m = re.match(r"description: '(.*)'\s*$", line)
        if m and re.search(r"(?<!')'(?!')", m.group(1)):
            failures.append(f"unescaped apostrophe ends the description early: {f.relative_to(REPO_ROOT)}:{lineno}")
        if line.startswith("description:"):
            break

if failures:
    print(f"FAIL: {len(failures)} problem(s) in {len(patterns)} Grep patterns and skill descriptions")
    for f in failures:
        print(f"  - {f}")
    print("Fix: write a plain pattern that over-matches, then READ each hit and classify it.")
    sys.exit(1)

print(f"OK: {len(patterns)} Grep patterns, none with look-around, all compile; every skill description parses")
