"""Phase B of Planning/AGENT_CONTROL_PLAN.md: scripted conversion of dialog call sites.

Rewrites, inside Igor ``Function`` bodies only:
    Abort <expr>                      -> IN2G_Abort(<expr>)
    DoAlert[/T=<title>] 0, <msg>      -> IN2G_Alert(0, <msg>[, title=<title>])
    DoAlert[/T=<title>] 1|2, <msg>    -> V_flag = IN2G_Alert(n, <msg>[, title=<title>])

Plain ``Abort`` (no message) is left alone: it is already silent. Commented-out lines,
Macro/Proc/Window bodies and ThreadSafe functions are skipped and reported. Files are
processed as bytes (latin-1 round trip) so non-UTF-8 files and CRLF line ends are preserved.

Usage (from the repo root):
    python Planning/agent_tools/convert_agent_sites.py            # dry run, report only
    python Planning/agent_tools/convert_agent_sites.py --write    # rewrite files
"""

from __future__ import annotations

import argparse
import re
import sys
from pathlib import Path

PACKAGES = ["Irena", "Nika", "Indra 2", "CanSAS"]
SKIP_FILES = {"IN2_AgentSupport.ipf"}

LINE_SPLIT = re.compile(r"[^\r\n]*(?:\r\n|\r|\n)|[^\r\n]+$")
ROUTINE_START = re.compile(
    r"^\s*(?:static\s+)?(?:(threadsafe)\s+)?(function|macro|proc|window|picture)\b",
    re.IGNORECASE,
)
ROUTINE_END = re.compile(r"^\s*(end|endmacro)\b", re.IGNORECASE)
ABORT = re.compile(r"^(?P<indent>[ \t]*)abort(?P<ws>[ \t]+)(?P<rest>.*)$", re.IGNORECASE)
DOALERT = re.compile(r"^(?P<indent>[ \t]*)doalert\b(?P<rest>.*)$", re.IGNORECASE)
TITLE_FLAG = re.compile(r"^\s*/T\s*=\s*", re.IGNORECASE)
TYPE_PART = re.compile(r"^\s*(?P<type>[012])\s*,\s*(?P<msg>.*)$")


def split_comment(text: str) -> tuple[str, str]:
    """Split Igor code into (first statement, tail incl. leading whitespace).

    The tail is a trailing // comment, or a further statement after a top-level ';'
    (e.g. ``DoAlert 0, "Pick a level";abort``), which is kept unchanged after the call.
    """
    in_str = False
    i = 0
    while i < len(text):
        c = text[i]
        if in_str:
            if c == "\\":
                i += 2
                continue
            if c == '"':
                in_str = False
        elif c == '"':
            in_str = True
        elif c == ";" or (c == "/" and text[i + 1 : i + 2] == "/"):
            code = text[:i]
            stripped = code.rstrip()
            return stripped, code[len(stripped) :] + text[i:]
        i += 1
    stripped = text.rstrip()
    return stripped, text[len(stripped) :]


def read_string_literal(text: str) -> tuple[str, str] | None:
    """Return (literal incl. quotes, remainder) if text starts with an Igor string literal."""
    if not text.startswith('"'):
        return None
    i = 1
    while i < len(text):
        if text[i] == "\\":
            i += 2
            continue
        if text[i] == '"':
            return text[: i + 1], text[i + 1 :]
        i += 1
    return None


def convert_abort(m: re.Match) -> str | None:
    expr, comment = split_comment(m.group("rest"))
    if not expr or expr.endswith("\\"):
        return None
    return f"{m.group('indent')}IN2G_Abort({expr}){comment}"


def convert_doalert(m: re.Match) -> str | None:
    rest = m.group("rest")
    title = None
    flag = TITLE_FLAG.match(rest)
    if flag:
        lit = read_string_literal(rest[flag.end() :])
        if lit is None:
            return None
        title, rest = lit
    tp = TYPE_PART.match(rest)
    if not tp:
        return None
    msg, comment = split_comment(tp.group("msg"))
    if not msg or msg.endswith("\\"):
        return None
    alert_type = tp.group("type")
    call = f"IN2G_Alert({alert_type}, {msg}" + (f", title={title}" if title else "") + ")"
    if alert_type != "0":
        call = "V_flag = " + call
    return f"{m.group('indent')}{call}{comment}"


def process_file(path: Path, write: bool, report: dict) -> None:
    raw = path.read_bytes()
    # Split on CR, LF, CRLF only. str.splitlines() would also split on \x85 and other
    # characters that occur inside UTF-8 sequences once decoded as latin-1.
    lines = LINE_SPLIT.findall(raw.decode("latin-1"))
    routine = None  # (kind, threadsafe)
    changed = False
    for idx, full in enumerate(lines):
        body = full.rstrip("\r\n")
        eol = full[len(body) :]
        if body.lstrip().startswith("//"):
            continue
        start = ROUTINE_START.match(body)
        if start:
            routine = (start.group(2).lower(), bool(start.group(1)))
            continue
        if ROUTINE_END.match(body):
            routine = None
            continue
        kind = None
        new = None
        if (m := ABORT.match(body)) is not None:
            kind = "abort"
            new = convert_abort(m)
            if new is None and not split_comment(m.group("rest"))[0]:
                continue  # plain Abort with only a comment
        elif (m := DOALERT.match(body)) is not None:
            kind = "doalert"
            new = convert_doalert(m)
        else:
            continue
        where = f"{path.relative_to(path.parents[2])}:{idx + 1}"
        if routine is None or routine[0] != "function" or routine[1]:
            report["skipped"].append(f"{where} (not in a plain Function): {body.strip()}")
            continue
        if new is None:
            report["skipped"].append(f"{where} (unparsed): {body.strip()}")
            continue
        report[kind] += 1
        if kind == "doalert" and "V_flag = IN2G_Alert" in new:
            report["question"] += 1
        lines[idx] = new + eol
        changed = True
    if changed:
        report["files"].append(str(path.relative_to(path.parents[2])))
        if write:
            path.write_bytes("".join(lines).encode("latin-1"))


# Operations known to create V_flag as a local variable when compiled in a function.
VFLAG_CREATORS = re.compile(
    r"^\s*(DoAlert|DoPrompt|DoWindow|PathInfo|ControlInfo|GetFileFolderInfo|FindValue|"
    r"FindLevel|FindLevels|NewPath|Open|LoadWave|HDF5OpenFile)\b",
    re.IGNORECASE,
)
VFLAG_WORD = re.compile(r"\bV_flag\b", re.IGNORECASE)
VFLAG_ASSIGN = re.compile(r"^(?P<indent>[ \t]*)V_flag = IN2G_Alert\(")


def fix_vflag(path: Path, write: bool, report: dict) -> None:
    """Second pass: declare V_flag where a converted question is its first use.

    ``V_flag = IN2G_Alert(...)`` compiles only if V_flag already exists (compile error 391
    otherwise). If no earlier line of the function mentions V_flag or contains an operation
    that creates it, the line becomes ``Variable V_flag = IN2G_Alert(...)``. Declaring it twice
    is compile error 25, so only the first use in a function is changed.
    """
    lines = LINE_SPLIT.findall(path.read_bytes().decode("latin-1"))
    in_function = False
    seen = False  # V_flag exists at this point of the function
    changed = False
    for idx, full in enumerate(lines):
        body = full.rstrip("\r\n")
        code = split_comment(body)[0] if not body.lstrip().startswith("//") else ""
        start = ROUTINE_START.match(body)
        if start:
            in_function = start.group(2).lower() == "function"
            seen = False
            continue
        if ROUTINE_END.match(body):
            in_function = False
            continue
        if not in_function or not code:
            continue
        m = VFLAG_ASSIGN.match(code)
        if m and not seen:
            lines[idx] = m.group("indent") + "Variable " + full[len(m.group("indent")) :]
            report["declared"].append(f"{path.relative_to(path.parents[2])}:{idx + 1}")
            changed = True
        if VFLAG_WORD.search(code) or VFLAG_CREATORS.match(code):
            seen = True
    if changed and write:
        path.write_bytes("".join(lines).encode("latin-1"))


QUESTION_CALL = re.compile(r"^(?P<head>[ \t]*(?:Variable )?V_flag = IN2G_Alert\([12],.*)\)$")


def set_agent_answer(path: Path, pattern: re.Pattern, answer: int, write: bool, report: dict) -> None:
    """Append agentAnswer=<answer> to IN2G_Alert questions whose line matches pattern."""
    lines = LINE_SPLIT.findall(path.read_bytes().decode("latin-1"))
    changed = False
    for idx, full in enumerate(lines):
        body = full.rstrip("\r\n")
        eol = full[len(body) :]
        code, tail = split_comment(body)
        m = QUESTION_CALL.match(code)
        if not m or "agentAnswer=" in code or not pattern.search(code):
            continue
        lines[idx] = f"{m.group('head')}, agentAnswer={answer}){tail}{eol}"
        report["answered"].append(f"{path.relative_to(path.parents[2])}:{idx + 1}")
        changed = True
    if changed and write:
        path.write_bytes("".join(lines).encode("latin-1"))


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--write", action="store_true", help="rewrite files (default: dry run)")
    parser.add_argument("--root", default="User Procedures", help="User Procedures folder")
    parser.add_argument(
        "--answer", nargs=2, metavar=("REGEX", "N"),
        help="only add agentAnswer=N to IN2G_Alert questions whose line matches REGEX",
    )
    args = parser.parse_args()
    root = Path(args.root).resolve()
    report = {"abort": 0, "doalert": 0, "question": 0, "skipped": [], "files": [], "declared": [],
              "answered": []}
    if args.answer:
        pattern, answer = re.compile(args.answer[0]), int(args.answer[1])
        for pkg in PACKAGES:
            for path in sorted((root / pkg).rglob("*.ipf")):
                if path.name not in SKIP_FILES:
                    set_agent_answer(path, pattern, answer, args.write, report)
        print(f"agentAnswer={answer} {'added' if args.write else 'to add'}: {len(report['answered'])}")
        for s in report["answered"]:
            print("  ", s)
        return 0
    for pkg in PACKAGES:
        for path in sorted((root / pkg).rglob("*.ipf")):
            if path.name not in SKIP_FILES:
                process_file(path, args.write, report)
                if args.write:
                    fix_vflag(path, args.write, report)
    print(f"V_flag declared at first use: {len(report['declared'])}")
    print(f"Abort -> IN2G_Abort: {report['abort']}")
    print(f"DoAlert -> IN2G_Alert: {report['doalert']} (questions: {report['question']})")
    print(f"Files {'changed' if args.write else 'to change'}: {len(report['files'])}")
    print(f"Skipped: {len(report['skipped'])}")
    for s in report["skipped"]:
        print("  ", s)
    return 0


if __name__ == "__main__":
    sys.exit(main())
