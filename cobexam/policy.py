"""What an answer may not do. Answers read stdin and write stdout, nothing else.

This keeps honest answers honest (no shelling out to cobc to "translate" a
program). It is not the sandbox: the container is (see docs/GRADING.md).
"""
import ast
import re

PYTHON_MODULES = {
    "__future__", "bisect", "calendar", "collections", "dataclasses", "datetime", "decimal",
    "enum", "fractions", "functools", "heapq", "io", "itertools", "locale", "math", "operator",
    "re", "string", "sys", "textwrap", "typing"}
PYTHON_NAMES = {"open", "exec", "eval", "compile", "__import__", "globals", "vars",
                "__builtins__", "breakpoint"}
RUST = [r"\bunsafe\b", r"\bextern\b", r"\bprocess\s*::\s*Command\b", r"\bCommand\b",
        r"\bstd\s*::\s*(fs|net|env|os)\b", r"\binclude(_str|_bytes)?\s*!", r"\basm\s*!"]


def _python(source):
    try:
        tree = ast.parse(source)
    except (SyntaxError, ValueError):
        return None  # the build step reports it
    for node in ast.walk(tree):
        names = []
        if isinstance(node, ast.Import):
            names = [a.name for a in node.names]
        elif isinstance(node, ast.ImportFrom):
            names = [node.module or "."]
        for name in names:
            if name.split(".")[0] not in PYTHON_MODULES:
                return "imports %s" % name
        if isinstance(node, ast.Name) and node.id in PYTHON_NAMES:
            return "uses %s" % node.id
        if isinstance(node, ast.Attribute) and (
                node.attr in ("modules", "open", "FileIO")
                or node.attr.startswith("__") and node.attr != "__init__"):
            return "uses .%s" % node.attr
    return None


def _rust(source):
    code = re.sub(r"//[^\n]*", "", source)
    for pattern in RUST:
        found = re.search(pattern, code)
        if found:
            return "uses %s" % found.group(0)
    # use std::{fs, process::Command} and friends
    for group in re.findall(r"\buse\s+std\s*::\s*\{(.*?)\}\s*;", code, re.S):
        found = re.search(r"\b(fs|net|env|os)\b", group)
        if found:
            return "uses std::%s" % found.group(0)
    return None


def _cobol(source, files=()):
    lines = []
    for line in source.upper().splitlines():
        if line[6:7] in ("*", "/") or line.lstrip().startswith("*"):
            continue
        lines.append(line.split("*>")[0])
    code = "\n".join(lines)
    own = {f[:-4].upper() for f in files if f.endswith(".cbl")}
    own |= set(re.findall(r"PROGRAM-ID\s*\.\s*[\"']?([A-Z0-9_-]+)", code))
    for target in re.findall(r"(?<![A-Z0-9-])CALL\s+(\S+)", code):
        if target.strip("\"'.") not in own or target[0] not in "\"'":
            return "calls %s" % target
    for target in re.findall(r"(?<![A-Z0-9-])ASSIGN\s+(?:TO\s+)?(\S+)", code):
        if target.strip("\"'.") not in ("KEYBOARD", "DISPLAY", "SORTWK"):
            return "opens %s" % target
    copybooks = {f[:-4].upper() for f in files if f.endswith(".cpy")}
    for found in re.finditer(r"(?<![A-Z0-9-])COPY\s+(\S+)", code):
        if found.group(1).strip("\"'.") not in copybooks:
            return "uses %s" % found.group(0)
    return None


def violation(language, source, files=()):
    """Why this answer is refused, or None. files: names COBOL may CALL and COPY."""
    if language == "cobol":
        return _cobol(source, files)
    return {"python": _python, "rust": _rust}[language](source)
