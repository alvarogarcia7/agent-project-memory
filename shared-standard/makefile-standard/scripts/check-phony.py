#!/usr/bin/env python3
"""Check the phony rule: every target has its own `.PHONY: <name>` line, placed after the target.

Usage: check-phony.py [Makefile]    exit 1 on any violation.
"""
import re
import sys

TARGET = re.compile(r"^([A-Za-z_][A-Za-z0-9_-]*):(?=\s|$)")
PHONY = re.compile(r"^\.PHONY:\s*(.*)$")


def main() -> int:
    path = sys.argv[1] if len(sys.argv) > 1 else "Makefile"
    lines = open(path).read().splitlines()
    targets = {}   # name -> line index of its rule
    phony = {}     # name -> line index of its own .PHONY line
    problems = []

    for i, line in enumerate(lines, 1):
        m = PHONY.match(line)
        if m:
            names = m.group(1).split()
            if len(names) != 1:
                problems.append(f"{path}:{i}: .PHONY line must declare exactly one target, found {len(names)}")
            for n in names:
                if n in phony:
                    problems.append(f"{path}:{i}: duplicate .PHONY for {n}")
                phony[n] = i
            continue
        t = TARGET.match(line)
        if t and t.group(1) not in targets and t.group(1) != ".PHONY":
            targets[t.group(1)] = i

    for name, line_no in targets.items():
        if name not in phony:
            problems.append(f"{path}:{line_no}: target '{name}' has no .PHONY line")
        elif phony[name] < line_no:
            problems.append(f"{path}:{phony[name]}: .PHONY for '{name}' must come after its target")

    for line in problems:
        print(line)
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
