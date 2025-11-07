#!/usr/bin/env python3
"""
Simple environment check with light ANSI color.

Usage:
  python scripts/script.py [--no-color]
"""

import os
import sys
import time
import importlib
from typing import List, Tuple, Optional

# ---------- config ----------
TO_CHECK: List[Tuple[str, str]] = [
    ("numpy", "NumPy"),
    ("pandas", "Pandas"),
    ("matplotlib", "Matplotlib"),
    ("sklearn", "scikit-learn"),
]

USE_COLOR = sys.stdout.isatty() and ("--no-color" not in sys.argv)

# Best-effort Windows color support (optional)
if USE_COLOR and os.name == "nt":
    try:
        import colorama  # type: ignore
        colorama.just_fix_windows_console()
    except Exception:
        pass

def c(code: str) -> str:
    return f"\033[{code}m" if USE_COLOR else ""

BOLD = c("1")
DIM = c("2")
CYAN = c("36")
GREEN = c("32")
RED = c("31")
RESET = c("0")

# ---------- tiny ui ----------
def banner(title: str, width: int = 72) -> None:
    width = max(50, width)
    line = f"{CYAN}{'=' * width}{RESET}"
    print(line)
    pad = max(0, width - len(title) - 2)
    print(f"{CYAN} {BOLD}{title}{RESET}{' ' * pad}")
    print(line)

def check_import(name: str) -> Tuple[bool, Optional[str], float]:
    start = time.perf_counter()
    try:
        m = importlib.import_module(name)
        ver = getattr(m, "__version__", None)
        ok = True
    except Exception as e:
        ver = f"{e.__class__.__name__}"
        ok = False
    return ok, ver, (time.perf_counter() - start)

def print_header() -> None:
    banner("Project environment")
    print(f"{BOLD}• Python exe{RESET} : {sys.executable}")
    print(f"{BOLD}• CWD       {RESET} : {os.getcwd()}")
    print(f"{BOLD}• Version   {RESET} : {sys.version.split()[0]}")
    print()

def print_table(results):
    label_w = max(10, max(len(lbl) for _, lbl in TO_CHECK))
    status_w = 8

    header = f"{BOLD}{'Package':<{label_w}}  {'Status':<{status_w}}  Version / Error{RESET}"
    print(header)
    print("-" * len(header))

    for (_, label), (ok, ver, dur) in zip(TO_CHECK, results):
        status = f"{GREEN}OK{RESET}" if ok else f"{RED}MISSING{RESET}"
        ver_str = ver or ""
        if ok and ver_str:
            ver_str = f"{ver_str} {DIM}({int(dur*1000)} ms){RESET}"
        print(f"{label:<{label_w}}  {status:<{status_w + (len(RESET)+len(GREEN) if ok else len(RESET)+len(RED))}}  {ver_str}")

def main() -> None:
    # drop our flag so it doesn't leak if someone imports this module
    if "--no-color" in sys.argv:
        sys.argv.remove("--no-color")

    print_header()
    results = [check_import(name) for name, _ in TO_CHECK]
    print_table(results)

    missing = [lbl for (name, lbl), (ok, _, _) in zip(TO_CHECK, results) if not ok]
    print()
    if missing:
        need = [name for (name, lbl) in TO_CHECK if lbl in missing]
        print(f"{RED}Tip:{RESET} inside your virtualenv run:")
        print("  pip install " + " ".join(need))
        sys.exit(1)
    else:
        print(f"{GREEN}All good. You're ready to go!{RESET}\n")

if __name__ == "__main__":
    main()

