#!/usr/bin/env python3
"""Install or check the global layer of agent-project-memory in a Claude home (default ~/.claude).

- hooks/: copies global/hooks/*.sh (mode 755).
- CLAUDE.md: the shared rules live between markers and are replaced on each run; your own text is kept.
- settings.json: adds this repo's hook entries; every other key and entry is kept.
Each file that changes is backed up first to <file>.bak-agent-project-memory-<timestamp>.

Usage:
  install-global.py [--home DIR]          install (idempotent)
  install-global.py [--home DIR] --check  exit 1 if anything is missing or out of date
"""
import argparse
import copy
import json
import shutil
import sys
import time
from pathlib import Path

REPO = Path(__file__).resolve().parent.parent
GLOBAL = REPO / "global"
BEGIN = "<!-- agent-project-memory:begin -->"
END = "<!-- agent-project-memory:end -->"
HOOK_FILES = ["commit-after-turn.sh", "block-pip.sh"]


def desired_claude_md(existing: str) -> str:
    block = f"{BEGIN}\n{(GLOBAL / 'CLAUDE.md').read_text().rstrip()}\n{END}\n"
    if BEGIN in existing and END in existing:
        pre, rest = existing.split(BEGIN, 1)
        _, post = rest.split(END, 1)
        return pre + block + post.lstrip("\n")
    if not existing:
        return block
    sep = "\n" if existing.endswith("\n") else "\n\n"
    return existing + sep + block


def is_ours(hook: dict) -> bool:
    cmd = hook.get("command", "")
    return any(f"/hooks/{name}" in cmd for name in HOOK_FILES)


def desired_settings(current: dict, home: Path) -> dict:
    out = copy.deepcopy(current)
    template = json.loads((GLOBAL / "settings.json").read_text())
    hooks = out.setdefault("hooks", {})
    for event, groups in template.get("hooks", {}).items():
        kept = []
        for group in hooks.get(event, []):
            if "hooks" not in group:
                kept.append(group)
                continue
            inner = [h for h in group["hooks"] if not is_ours(h)]
            if inner:
                kept.append({**group, "hooks": inner})
        for group in groups:
            ours = copy.deepcopy(group)
            for h in ours["hooks"]:
                h["command"] = h["command"].replace("$HOME/.claude", str(home))
            kept.append(ours)
        hooks[event] = kept
    return out


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--home", default=str(Path.home() / ".claude"))
    ap.add_argument("--check", action="store_true")
    args = ap.parse_args()

    home = Path(args.home).expanduser().resolve()
    hooks_dir = home / "hooks"
    problems = []

    for name in HOOK_FILES:
        src = (GLOBAL / "hooks" / name).read_bytes()
        dst = hooks_dir / name
        if not dst.exists() or dst.read_bytes() != src:
            problems.append(f"hook missing or out of date: {dst}")

    claude_md = home / "CLAUDE.md"
    old_md = claude_md.read_text() if claude_md.exists() else ""
    new_md = desired_claude_md(old_md)
    if new_md != old_md:
        problems.append(f"managed block needs updating: {claude_md}")

    settings = home / "settings.json"
    old_settings = json.loads(settings.read_text()) if settings.exists() else {}
    new_settings = desired_settings(old_settings, home)
    if new_settings != old_settings:
        problems.append(f"hook entries need updating: {settings}")

    if args.check:
        if problems:
            print("\n".join(problems))
            return 1
        print(f"global layer is installed and up to date in {home}")
        return 0

    stamp = time.strftime("%Y%m%dT%H%M%S")
    home.mkdir(parents=True, exist_ok=True)
    hooks_dir.mkdir(exist_ok=True)
    for name in HOOK_FILES:
        dst = hooks_dir / name
        shutil.copyfile(GLOBAL / "hooks" / name, dst)
        dst.chmod(0o755)

    if new_md != old_md:
        if claude_md.exists():
            shutil.copyfile(claude_md, f"{claude_md}.bak-agent-project-memory-{stamp}")
        claude_md.write_text(new_md)

    if new_settings != old_settings:
        if settings.exists():
            shutil.copyfile(settings, f"{settings}.bak-agent-project-memory-{stamp}")
        settings.write_text(json.dumps(new_settings, indent=2) + "\n")
        json.loads(settings.read_text())  # verify it still parses

    print(f"installed global layer into {home}")
    if problems:
        print("changed:")
        print("\n".join("  " + p for p in problems))
    return 0


if __name__ == "__main__":
    sys.exit(main())
