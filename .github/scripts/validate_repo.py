#!/usr/bin/env python3
"""Validate GitVerse repository structure, relative Markdown links, and Mermaid syntax."""

from __future__ import annotations

import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]

REQUIRED_PATHS = [
    "README.md",
    "LICENSE",
    "CONTRIBUTING.md",
    "CODE_OF_CONDUCT.md",
    "SECURITY.md",
    ".gitignore",
    "00-getting-started/README.md",
    "01-git-fundamentals/README.md",
    "02-essential-commands/README.md",
    "03-branching-and-merging/README.md",
    "04-github-and-remote-repositories/README.md",
    "05-collaboration-and-open-source/README.md",
    "06-advanced-git/README.md",
    "07-disaster-recovery-lab/README.md",
    "08-real-world-projects/README.md",
    "visual-guides/README.md",
    "practice-lab/README.md",
    "cheat-sheets/README.md",
    "resources/README.md",
]

VALID_MERMAID_HEADERS = (
    "flowchart ",
    "graph ",
    "sequenceDiagram",
    "gitGraph",
    "stateDiagram",
    "stateDiagram-v2",
    "classDiagram",
    "erDiagram",
    "xychart-beta",
)

LINK_RE = re.compile(r"!?\[[^\]]*\]\(([^)]+)\)")


def strip_fenced_blocks(text: str) -> tuple[str, list[tuple[int, str, str]]]:
    """Return text outside fenced code blocks and a list of (start_line, lang, content)."""
    outside_lines: list[str] = []
    blocks: list[tuple[int, str, str]] = []
    in_fence = False
    fence_marker = ""
    fence_lang = ""
    fence_start = 0
    fence_buf: list[str] = []

    for idx, line in enumerate(text.splitlines(), start=1):
        stripped = line.lstrip()
        if not in_fence:
            if stripped.startswith("```") or stripped.startswith("~~~"):
                in_fence = True
                fence_marker = stripped[:3]
                fence_lang = stripped[3:].strip().lower()
                fence_start = idx
                fence_buf = []
            else:
                outside_lines.append(line)
        else:
            if stripped.startswith(fence_marker) and stripped[3:].strip() == "":
                in_fence = False
                blocks.append((fence_start, fence_lang, "\n".join(fence_buf)))
            else:
                fence_buf.append(line)

    if in_fence:
        blocks.append((fence_start, "__UNCLOSED__", "\n".join(fence_buf)))

    return "\n".join(outside_lines), blocks


def validate_markdown_file(md_path: Path) -> list[str]:
    errors: list[str] = []
    rel = md_path.relative_to(ROOT)
    text = md_path.read_text(encoding="utf-8")

    outside_text, blocks = strip_fenced_blocks(text)

    for start_line, lang, content in blocks:
        if lang == "__UNCLOSED__":
            errors.append(f"{rel}:{start_line}: Unclosed fenced code block")
            continue
        if lang == "mermaid":
            lines = [ln.strip() for ln in content.splitlines() if ln.strip() and not ln.strip().startswith("%%")]
            if not lines:
                errors.append(f"{rel}:{start_line}: Empty Mermaid diagram")
                continue
            header = lines[0]
            if not any(header.startswith(h) for h in VALID_MERMAID_HEADERS):
                errors.append(f"{rel}:{start_line}: Invalid or unsupported Mermaid header '{header}'")
            if re.search(r"<(br|b|i|strong|em|code|span|div)\b", content, re.IGNORECASE):
                errors.append(f"{rel}:{start_line}: Raw HTML tag found inside Mermaid diagram")

    # Remove inline code spans before scanning links
    cleaned_lines = []
    for line in outside_text.splitlines():
        cleaned_lines.append(re.sub(r"`[^`]*`", "", line))
    cleaned_text = "\n".join(cleaned_lines)

    for match in LINK_RE.finditer(cleaned_text):
        target = match.group(1).strip()
        if not target or target.startswith(("#", "http://", "https://", "mailto:")):
            continue
        # Strip optional title and anchor
        target_path_str = target.split()[0].split("#", 1)[0]
        if not target_path_str:
            continue
        resolved = (md_path.parent / target_path_str).resolve()
        if not resolved.exists():
            errors.append(f"{rel}: Broken relative link -> {target}")

    return errors


def main() -> int:
    errors: list[str] = []

    for req in REQUIRED_PATHS:
        if not (ROOT / req).exists():
            errors.append(f"Missing required path: {req}")

    md_files = sorted(ROOT.rglob("*.md"))
    for md_file in md_files:
        errors.extend(validate_markdown_file(md_file))

    print(f"Checked {len(md_files)} Markdown files.")
    if errors:
        print(f"Found {len(errors)} validation issue(s):")
        for err in errors:
            print(f"  - {err}")
        return 1

    print("All structure, link, fence, and Mermaid checks passed.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
