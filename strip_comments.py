#!/usr/bin/env python3
"""Strip REM comments from the line-numbered Djupet BASIC source."""

import argparse
import re
import sys
from pathlib import Path


STRINGS = re.compile(r'"(?:[^"]|"")*"')
COMMENT = re.compile(r"(?:^|:)\s*REM(?:\s|$)", re.IGNORECASE)
TARGET = re.compile(r"\b(?:GOTO|GOSUB|THEN|ELSE)\s*(\d+)\b", re.IGNORECASE)
LINE = re.compile(r"^\s*(\d+)\s+(.*)$")


def mask_strings(text):
    return STRINGS.sub(lambda match: " " * len(match.group()), text)


def strip_comments(source):
    lines = []
    targets = set()
    executable_lines = set()

    for line in source.splitlines():
        if not line.strip():
            continue
        match = LINE.fullmatch(line)
        if not match:
            raise ValueError(f"Not a numbered BASIC line: {line}")
        number, body = match.groups()
        comment = COMMENT.search(mask_strings(body))
        code = body[:comment.start()].rstrip() if comment else body.rstrip()
        lines.append((number, code))
        if code:
            executable_lines.add(int(number))
            targets.update(int(target) for target in TARGET.findall(mask_strings(code)))

    result = []
    for number, code in lines:
        if code:
            result.append(f"{number} {code}")
        elif int(number) in targets and int(number) not in executable_lines:
            result.append(f"{number} REM")
    return "\n".join(result) + "\n"


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("source", type=Path, help="BASIC source file")
    args = parser.parse_args()
    try:
        sys.stdout.write(strip_comments(args.source.read_text(encoding="utf-8")))
    except (OSError, ValueError) as error:
        parser.exit(1, f"{parser.prog}: {error}\n")


if __name__ == "__main__":
    main()
