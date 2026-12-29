#!/usr/bin/env python3
"""Mobile-friendly, colorized, filterable Termux alias cheat-sheet viewer."""

import argparse
import os
import re
import shutil
import subprocess
import sys
import textwrap
from typing import List, Tuple

ENTRY_RE = re.compile(r"^-\s+`([^`]+)`\s+[—-]\s+(.+?)(?:\s+\(`([^`]+)`\))?\s*$")

SECTION_COLORS = [
    "38;5;51",   # Cyan
    "38;5;213",  # Pink
    "38;5;226",  # Yellow
    "38;5;118",  # Green
    "38;5;208",  # Orange
    "38;5;141",  # Purple
    "38;5;49",   # Mint
    "38;5;39",   # Sky Blue
]

ESC = "\x1b"
RST = f"{ESC}[0m"
BOLD = f"{ESC}[1m"
DIM = f"{ESC}[2m"


def parse_markdown(path: str) -> List[Tuple[str, List[Tuple[str, str, str]]]]:
    sections: List[Tuple[str, List[Tuple[str, str, str]]]] = []
    cur_title = None
    cur_items: List[Tuple[str, str, str]] = []

    with open(path, "r", encoding="utf-8") as f:
        for raw in f:
            line = raw.strip()
            if line.startswith("## "):
                if cur_title is not None and cur_items:
                    sections.append((cur_title, cur_items))
                cur_title = line[3:].strip()
                cur_items = []
                continue
            m = ENTRY_RE.match(line)
            if m and cur_title is not None:
                cur_items.append((m.group(1), m.group(2).strip(), (m.group(3) or "").strip()))

    if cur_title is not None and cur_items:
        sections.append((cur_title, cur_items))
    return sections


def render(
    sections: List[Tuple[str, List[Tuple[str, str, str]]]],
    query: str,
    show_cmd: bool,
    cols: int,
    use_color: bool,
) -> Tuple[str, int]:
    width = max(36, min(cols, 78))
    q = query.lower().strip()

    filtered: List[Tuple[str, List[Tuple[str, str, str]]]] = []
    total_count = 0
    for title, items in sections:
        if q:
            if q in title.lower():
                matched = items
            else:
                matched = [
                    it for it in items
                    if q in it[0].lower() or q in it[1].lower() or q in it[2].lower()
                ]
        else:
            matched = items
        if matched:
            filtered.append((title, matched))
            total_count += len(matched)

    def c(code: str, text: str) -> str:
        return f"{ESC}[{code}m{text}{RST}" if use_color else text

    lines: List[str] = []
    bar = "━" * width
    title_txt = "TERMUX ALIASES & TOOLS"
    if q:
        title_txt += f"  [filter: {query}]"
    lines.append(c("1;38;5;51", bar))
    lines.append(
        c("1;38;5;226", f" {title_txt}")
        + c("2;37", f"  ({total_count} item)")
    )
    lines.append(c("1;38;5;213", bar))

    if not filtered:
        lines.append("")
        lines.append(c("38;5;203", f"  Tidak ada alias yang cocok dengan '{query}'."))
        lines.append("")
        return "\n".join(lines) + "\n", len(lines)

    # Dynamic key column width clamped nicely for narrow portrait screens
    max_key = max(len(it[0]) for _, items in filtered for it in items)
    key_w = max(10, min(max_key, 15 if width < 58 else 18))
    indent = 2 + key_w + 2
    desc_w = max(16, width - indent)

    for idx, (sec_title, items) in enumerate(filtered):
        color = SECTION_COLORS[idx % len(SECTION_COLORS)]
        lines.append("")
        hdr = f" ▸ {sec_title} "
        tail_len = max(2, width - len(hdr) - 1)
        lines.append(c(f"1;{color}", f"{hdr}{'─' * tail_len}"))

        for key, desc, cmd in items:
            key_fmt = key.ljust(key_w) if len(key) <= key_w else key
            wrapped = textwrap.wrap(desc, width=desc_w) or [desc]

            if len(key) <= key_w:
                lines.append(f"  {c('1;38;5;118', key_fmt)}  {c('38;5;252', wrapped[0])}")
                for cont in wrapped[1:]:
                    lines.append(f"{' ' * indent}{c('38;5;252', cont)}")
            else:
                lines.append(f"  {c('1;38;5;118', key)}")
                for cont in wrapped:
                    lines.append(f"{' ' * indent}{c('38;5;252', cont)}")

            if show_cmd and cmd:
                cmd_wrapped = textwrap.wrap(f"→ {cmd}", width=desc_w) or [f"→ {cmd}"]
                for cw in cmd_wrapped:
                    lines.append(f"{' ' * indent}{c('2;38;5;117', cw)}")

    lines.append("")
    lines.append(c("2;37", " Tips: aliases <kata> (cari) · aliases -v (detail) · aliases-edit"))
    return "\n".join(lines) + "\n", len(lines)


def main() -> int:
    parser = argparse.ArgumentParser(
        prog="aliases",
        description="Tampilkan daftar alias Termux secara rapi & responsif.",
    )
    parser.add_argument("query", nargs="?", default="", help="Kata kunci filter (opsional)")
    parser.add_argument("-v", "--cmd", action="store_true", help="Tampilkan perintah asli")
    parser.add_argument("--no-pager", action="store_true", help="Cetak langsung tanpa less")
    parser.add_argument("--no-color", action="store_true", help="Matikan warna ANSI")
    args = parser.parse_args()

    md_path = os.path.expanduser("~/.termux-aliases.md")
    if not os.path.isfile(md_path):
        print(f"[error] File tidak ditemukan: {md_path}", file=sys.stderr)
        return 1

    term = shutil.get_terminal_size((58, 24))
    cols = int(os.environ.get("COLUMNS", term.columns))
    rows = int(os.environ.get("LINES", term.lines))
    is_tty = sys.stdout.isatty()
    use_color = is_tty and not args.no_color

    sections = parse_markdown(md_path)
    output, line_count = render(sections, args.query, args.cmd, cols, use_color)

    if is_tty and not args.no_pager and line_count > max(rows - 2, 10) and shutil.which("less"):
        proc = subprocess.Popen(["less", "-RFX"], stdin=subprocess.PIPE)
        try:
            proc.communicate(input=output.encode("utf-8"))
        except BrokenPipeError:
            pass
    else:
        sys.stdout.write(output)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
