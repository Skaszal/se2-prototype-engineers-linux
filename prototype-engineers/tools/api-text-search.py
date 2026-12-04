#!/usr/bin/env python3
"""Return unique regex matches from the ASCII view of selected managed assemblies."""
import re, sys
from pathlib import Path

folder, pattern = Path(sys.argv[1]), re.compile(sys.argv[2])
for dll in sorted(folder.glob('*.dll')):
    if not re.match(r'^(VRage|Game2|SpaceEngineers2|Keen)', dll.name):
        continue
    data = dll.read_bytes().decode('ascii', errors='ignore')
    matches = list(dict.fromkeys(m.group(0) for m in pattern.finditer(data)))[:8]
    if matches:
        print(f'{dll.name:<40} {\", \".join(matches)}')
