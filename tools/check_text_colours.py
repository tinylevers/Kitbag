#!/usr/bin/env python3
"""Checks that the text the system styles itself has Kitbag's readable secondary colour (see docs/accessibility.md).

SwiftUI draws a Section's header and footer, a LabeledContent's value, a ContentUnavailableView's description and a text
field's placeholder in the system's secondary grey, about 3.4:1 on a light surface. Kitbag wraps each in
`.foregroundStyle(Color.secondaryText)` (4.5:1 or better). This script counts them and fails when one is missing, or when a
faint system colour is used for text. Run it from the repository root:

    python3 tools/check_text_colours.py
"""

import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
FILES = sorted((ROOT / "App").rglob("*.swift"))
COLOUR = "secondaryText"


def closure_end(text: str, start: int, opening: str = "{", closing: str = "}") -> int:
    """Index just after the bracket that closes the one opened right before `start`."""
    depth = 1
    i = start
    while depth and i < len(text):
        if text[i] == opening:
            depth += 1
        elif text[i] == closing:
            depth -= 1
        i += 1
    return i


def expression_end(text: str, start: int) -> int:
    """Index of the comma or closing parenthesis that ends the argument starting at `start`."""
    depth = 0
    for i in range(start, len(text)):
        c = text[i]
        if c in "([{":
            depth += 1
        elif c in ")]}":
            if depth == 0:
                return i
            depth -= 1
        elif c == "," and depth == 0:
            return i
    return len(text)


def line_of(text: str, index: int) -> int:
    return text.count("\n", 0, index) + 1


counts = {"header": 0, "footer": 0, "value": 0, "description": 0, "prompt": 0}
problems: list[str] = []

for path in FILES:
    text = path.read_text(encoding="utf-8")
    name = path.relative_to(ROOT)

    for match in re.finditer(r"(?:\}\s*|\(\s*)(header|footer):\s*\{", text):
        kind = match.group(1)
        counts[kind] += 1
        body = text[match.end() : closure_end(text, match.end())]
        if COLOUR not in body:
            problems.append(f"{name}:{line_of(text, match.start())}: a {kind} without {COLOUR}")

    for match in re.finditer(r"description:\s*\{", text):
        counts["description"] += 1
        body = text[match.end() : closure_end(text, match.end())]
        if COLOUR not in body:
            problems.append(f"{name}:{line_of(text, match.start())}: a description without {COLOUR}")

    # LabeledContent { value } label: { ... }: the first closure is the value.
    for match in re.finditer(r"LabeledContent\s*\{", text):
        counts["value"] += 1
        body = text[match.end() : closure_end(text, match.end())]
        if COLOUR not in body:
            problems.append(f"{name}:{line_of(text, match.start())}: a labelled value without {COLOUR}")

    for match in re.finditer(r"\bprompt:\s*", text):
        line_start = text.rfind("\n", 0, match.start()) + 1
        if re.match(r"\s*(let|var)\s", text[line_start : match.start()]):
            continue
        end = expression_end(text, match.end())
        argument = text[match.end() : end].strip()
        # A parameter declaration (`prompt: Text`) or a value handed on (`prompt: prompt`) is not a prompt of its own.
        if argument in ("Text", "prompt"):
            continue
        counts["prompt"] += 1
        if COLOUR not in argument:
            problems.append(f"{name}:{line_of(text, match.start())}: a prompt without {COLOUR}")

    # Faint system colours for text. A chevron is a decorative disclosure mark, so it may stay `.tertiary`.
    for number, line in enumerate(text.split("\n"), start=1):
        if re.search(r"foregroundStyle\(\s*\.(secondary|tertiary|quaternary)\s*\)", line) and "chevron" not in line:
            problems.append(f"{name}:{number}: a faint system colour: {line.strip()[:80]}")
        if re.search(r"foregroundColor\(\s*\.(secondary|gray)\b", line):
            problems.append(f"{name}:{number}: a faint system colour: {line.strip()[:80]}")
        # Text drawn as the primary colour at an opacity, on a surface: white at 0.7 is 4.4:1 on the lightest dark course block
        # and 4.9:1 on the dark sticky note; at 0.6 it is 3.7:1. Text on a course block uses 0.8. Marks, rules and grid lines
        # (graphics) are not text and are skipped.
        faded = re.search(r"foregroundStyle\(\s*(?:Color)?\.primary\.opacity\((0?\.\d+)\)", line)
        context = " ".join(text.split("\n")[max(number - 3, 0) : number])
        if faded and float(faded.group(1)) < 0.7 and not re.search(
            r"AxisGridLine|RuleMark|PointMark|AreaMark|LineMark|BarMark|Circle|Rectangle|\.fill\(|stroke", context
        ):
            problems.append(f"{name}:{number}: text faded below 0.7: {line.strip()[:80]}")
        if re.search(r"UIColor\.(tertiaryLabel|quaternaryLabel|placeholderText)", line):
            problems.append(f"{name}:{number}: a faint UIKit colour: {line.strip()[:80]}")

print(
    "system-styled text with {c}: {header} headers, {footer} footers, {value} labelled values, {description} descriptions, "
    "{prompt} prompts".format(c=COLOUR, **counts)
)
if problems:
    print("\n".join(problems))
    sys.exit(1)
print("ok")
