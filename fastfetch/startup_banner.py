#!/usr/bin/env python3
"""Colorful animated Logo + Fastfetch side-by-side startup banner (Termux, Linux & macOS)."""

import os
import platform
import random
import re
import shutil
import subprocess
import sys
import time

ESC = "\x1b"
RESET = f"{ESC}[0m"
CLEAR_LINE = f"{ESC}[2K"
ANSI_RE = re.compile(r"\x1b\[[0-9;?]*[a-zA-Z]")


def detect_env_title() -> str:
    if os.environ.get("TERMUX_VERSION") or "com.termux" in os.environ.get("PREFIX", ""):
        return "» OKTA · TERMUX SHELL «"
    if os.path.exists("/etc/arch-release"):
        return "» OKTA · ARCH SHELL «"
    sys_name = platform.system().upper()
    if sys_name == "DARWIN":
        return "» OKTA · MACOS SHELL «"
    return "» OKTA · LINUX SHELL «"


ENV_SUBTITLE = detect_env_title().center(35)

LOGO_LINES = [
    "  ██████╗ ██╗  ██╗████████╗ █████╗ ",
    " ██╔═══██╗██║ ██╔╝╚══██╔══╝██╔══██╗",
    " ██║   ██║█████╔╝    ██║   ███████║",
    " ██║   ██║██╔═██╗    ██║   ██╔══██║",
    " ╚██████╔╝██║  ██╗   ██║   ██║  ██║",
    "  ╚═════╝ ╚═╝  ╚═╝   ╚═╝   ╚═╝  ╚═╝",
    "  ──────────────────────────────── ",
    ENV_SUBTITLE,
]

COMPACT_LOGO = [
    "  ▄████▄  ",
    " ██▀  ▀██ ",
    " ██    ██ ",
    " ██▄  ▄██ ",
    "  ▀████▀  ",
    " ╔══════╗ ",
    " ║ OKTA ║ ",
    " ╚══════╝ ",
]

# Full-spectrum vibrant neon rainbow gradient
RAINBOW = [
    "38;5;196",  # Red
    "38;5;208",  # Orange
    "38;5;226",  # Yellow
    "38;5;118",  # Lime Green
    "38;5;48",   # Mint / Emerald
    "38;5;51",   # Neon Cyan
    "38;5;39",   # Electric Blue
    "38;5;135",  # Purple
    "38;5;201",  # Hot Magenta
    "38;5;213",  # Neon Pink
]

NOISE = "#@$%&*+=?/:;"
BUDGET = 0.45


def colorize_horizontal_rainbow(text: str, shift: int = 0) -> str:
    """Apply smooth per-character rainbow gradient across a line."""
    if not text.strip():
        return text
    n = len(text)
    out = []
    for idx, ch in enumerate(text):
        if ch == " ":
            out.append(" ")
        else:
            c = RAINBOW[((idx * len(RAINBOW)) // max(n, 1) + shift) % len(RAINBOW)]
            out.append(f"{ESC}[1;{c}m{ch}")
    out.append(RESET)
    return "".join(out)


def truncate_ansi(s: str, max_cols: int) -> str:
    """Truncate string containing ANSI escape codes to fit max_cols visible characters."""
    if max_cols <= 0:
        return ""
    out = []
    vis = 0
    i = 0
    n = len(s)
    while i < n and vis < max_cols:
        if s[i] == "\x1b":
            m = ANSI_RE.match(s, i)
            if m:
                out.append(m.group(0))
                i = m.end()
                continue
        out.append(s[i])
        vis += 1
        i += 1
    out.append(RESET)
    return "".join(out)


def detect_shell_label() -> str:
    sh = os.environ.get("BANNER_SHELL") or os.environ.get("SHELL") or "zsh"
    name = os.path.basename(sh)
    try:
        out = subprocess.run(
            [sh, "--version"],
            stdout=subprocess.PIPE,
            stderr=subprocess.DEVNULL,
            text=True,
            timeout=1.0,
        ).stdout.splitlines()[0]
        m = re.search(r"(\d+\.\d+(?:\.\d+)?)", out)
        if m:
            return f"{name} {m.group(1)}"
    except Exception:
        pass
    return name


def get_fastfetch_lines() -> list[str]:
    cfg = os.path.expanduser("~/.config/fastfetch/config.jsonc")
    cmd = ["fastfetch", "--logo", "none", "--pipe", "false"]
    if os.path.exists(cfg):
        cmd.extend(["-c", cfg])
    try:
        res = subprocess.run(
            cmd,
            stdout=subprocess.PIPE,
            stderr=subprocess.DEVNULL,
            text=True,
            timeout=2.5,
        )
        lines = [line.rstrip() for line in res.stdout.splitlines() if line.strip()]
        shell_label = detect_shell_label()
        fixed = []
        for idx, line in enumerate(lines):
            plain = ANSI_RE.sub("", line).strip()
            if idx == 1 and plain and set(plain) <= {"━", "─", "-"}:
                line = colorize_horizontal_rainbow("━" * max(len(plain), 14), shift=0)
            elif "startup_banner.py" in line or ("Shell" in plain and "python" in plain.lower()):
                line = re.sub(
                    r"(❯\s*(?:\x1b\[[0-9;]*m)*).*",
                    rf"\1{ESC}[38;5;156m{shell_label}{RESET}",
                    line,
                )
            fixed.append(line)
        return fixed
    except Exception:
        host = platform.node() or "shell"
        return [
            f"{ESC}[1;38;5;204mokta{ESC}[1;38;5;226m@{ESC}[1;38;5;51m{host}{RESET}",
            colorize_horizontal_rainbow("━━━━━━━━━━━━━━"),
            f"{ESC}[1;38;5;118mShell{ESC}[0m {ESC}[38;5;226m❯{ESC}[0m {ESC}[38;5;156m{detect_shell_label()}{RESET}",
        ]


def build_rows(cols: int) -> list[tuple[int, str, str, str]]:
    """Build (row_idx, plain_logo, colored_logo, ansi_info) tuples side-by-side."""
    ff_lines = get_fastfetch_lines()
    use_wide = cols >= 72
    logo = LOGO_LINES if use_wide else COMPACT_LOGO
    logo_w = max(len(l) for l in logo)
    gap = "  "
    info_budget = max(10, cols - logo_w - len(gap) - 1)

    total = max(len(logo), len(ff_lines))
    logo_offset = max(0, (total - len(logo)) // 2)
    ff_offset = max(0, (total - len(ff_lines)) // 2)

    rows = []
    for i in range(total):
        li = i - logo_offset
        fi = i - ff_offset
        l_raw = logo[li] if 0 <= li < len(logo) else ""
        l_pad = l_raw.ljust(logo_w)
        l_colored = colorize_horizontal_rainbow(l_pad, shift=i) if l_raw.strip() else l_pad
        f_raw = ff_lines[fi] if 0 <= fi < len(ff_lines) else ""
        f_fit = truncate_ansi(f_raw, info_budget) if f_raw else ""
        rows.append((i, l_pad, l_colored, f_fit))
    return rows


def glitch_text(text: str, intensity: float = 0.45) -> str:
    return "".join(
        random.choice(NOISE) if ch not in (" ", "\t") and random.random() < intensity else ch
        for ch in text
    )


def render_animated(rows: list[tuple[int, str, str, str]]) -> None:
    write = sys.stdout.write
    flush = sys.stdout.flush
    n = max(len(rows), 1)
    step_delay = BUDGET / (n * 2.4)

    write(f"{ESC}[?25l\n")
    flush()
    try:
        for i, l_pad, l_colored, f_fit in rows:
            plain_info = ANSI_RE.sub("", f_fit)
            if l_pad.strip() or plain_info.strip():
                gc_logo = RAINBOW[i % len(RAINBOW)]
                gc_info = RAINBOW[(i + 4) % len(RAINBOW)]
                g_logo = glitch_text(l_pad, 0.45)
                g_info = glitch_text(plain_info, 0.35)
                write(
                    f"\r{CLEAR_LINE}{ESC}[1;{gc_logo}m{g_logo}{RESET}  "
                    f"{ESC}[{gc_info}m{g_info}{RESET}"
                )
                flush()
                time.sleep(step_delay)
            write(f"\r{CLEAR_LINE}{l_colored}  {f_fit}\n")
            flush()
            time.sleep(step_delay * 0.55)
        write("\n")
        flush()
    except KeyboardInterrupt:
        write(f"{RESET}\n")
        flush()
    finally:
        write(f"{RESET}{ESC}[?25h")
        flush()


def main() -> None:
    try:
        sys.stdout.reconfigure(encoding="utf-8", errors="replace")
    except Exception:
        pass

    cols = shutil.get_terminal_size((64, 24)).columns
    rows = build_rows(cols)

    if sys.stdout.isatty() or "--animate" in sys.argv:
        render_animated(rows)
    else:
        for _, _, l_colored, f_fit in rows:
            sys.stdout.write(f"{l_colored}  {f_fit}\n")


if __name__ == "__main__":
    main()
