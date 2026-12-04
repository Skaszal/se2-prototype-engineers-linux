#!/usr/bin/env python3
"""Find game namespaces outside the Game/ adapter during an MSBuild compile."""
import re
import sys
from pathlib import Path

using = re.compile(
    r"^\s*(global\s+)?using\s+(static\s+)?(\w+\s*=\s*)?"
    r"Keen\.(?!VRage\.Library\.Mathematics\b)"
)
for name in Path(sys.argv[1]).read_text().splitlines():
    if not name:
        continue
    source = Path(name)
    try:
        lines = source.read_text(encoding="utf-8-sig").splitlines()
    except (OSError, UnicodeError):
        continue
    for number, line in enumerate(lines, 1):
        if using.search(line):
            print(f"{source}({number}): game namespace outside the Game/ adapter: {line.strip()}")
