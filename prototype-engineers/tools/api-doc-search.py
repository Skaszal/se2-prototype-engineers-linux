#!/usr/bin/env python3
"""Search shipped XML documentation files for API names or summaries."""
import re, sys, html, xml.etree.ElementTree as ET
from pathlib import Path
folder, pattern, maximum = Path(sys.argv[1]), re.compile(sys.argv[2], re.I), int(sys.argv[3])
count = 0
for file in sorted(folder.glob('*.xml')):
    if not re.match(r'^(VRage|Game2|SpaceEngineers2)', file.name):
        continue
    try:
        root = ET.parse(file).getroot()
    except (ET.ParseError, OSError):
        continue
    for member in root.findall('./members/member'):
        name = member.get('name', '')
        summary_node = member.find('summary')
        summary = ''
        if summary_node is not None:
            serialized = ET.tostring(summary_node, encoding='unicode')
            serialized = re.sub(r'<see\s+(?:cref|langword)="(?:\w:)?([^"]+)"\s*/>', r'\1', serialized)
            summary = html.unescape(re.sub(r'<[^>]+>', '', serialized))
            summary = ' '.join(summary.split())
        if pattern.search(name) or pattern.search(summary):
            summary = summary[:160] + ('...' if len(summary) > 160 else '')
            print(f'{name}\n    {summary}   [{file.stem}]')
            count += 1
            if count >= maximum:
                print('... more; tighten the regex.')
                raise SystemExit(0)
