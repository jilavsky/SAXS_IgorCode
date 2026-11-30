"""Compile through the Igor MCP server and auto-fix V_flag declaration errors.

Error 25 on 'Variable V_flag = IN2G_Alert(' -> drop 'Variable '.
Error 391 on 'V_flag = IN2G_Alert('        -> add 'Variable '.
Fixes go to the git working copy and are copied to the SVN trunk. Stops on anything else.
"""
import re
import shutil
import subprocess
import sys
from pathlib import Path

GIT = Path("/Users/ilavsky/GitHub/SAXS_IgorCode/User Procedures")
SVN = Path.home() / "Igor Pro SVN/trunk/User Procedures"
CLIENT = ["python3", "-I", "/tmp/igor_mcp_client/igormcp.py", "call", "compile_procedures", "{}"]
LINE_SPLIT = re.compile(r"[^\r\n]*(?:\r\n|\r|\n)|[^\r\n]+$")
ERR = re.compile(r'Compile error (\d+):.*?\nLocation: function "([^"]*)", file "([^"]*)", line (\d+)', re.S)

index = {}
for p in GIT.rglob("*.ipf"):
    index.setdefault(p.name.lower(), []).append(p)

for iteration in range(int(sys.argv[1]) if len(sys.argv) > 1 else 80):
    out = subprocess.run(CLIENT, capture_output=True, text=True, timeout=600).stdout
    if "compiled successfully" in out and "Compile error" not in out:
        print(f"[{iteration}] COMPILED OK")
        break
    m = ERR.search(out)
    if not m:
        print(f"[{iteration}] unexpected output:\n{out[:1500]}")
        break
    code, func, fname, line = m.group(1), m.group(2), m.group(3), int(m.group(4))
    paths = index.get(fname.lower(), [])
    if len(paths) != 1:
        print(f"[{iteration}] cannot map file {fname}: {paths}\n{out[:800]}")
        break
    path = paths[0]
    lines = LINE_SPLIT.findall(path.read_bytes().decode("latin-1"))
    src = lines[line]
    stripped = src.lstrip(" \t")
    indent = src[: len(src) - len(stripped)]
    if code == "25" and stripped.startswith("Variable V_flag = IN2G_Alert("):
        lines[line] = indent + stripped[len("Variable "):]
    elif code == "391" and stripped.startswith("V_flag = IN2G_Alert("):
        lines[line] = indent + "Variable " + stripped
    else:
        print(f"[{iteration}] needs manual fix: error {code} in {func} ({fname}:{line + 1})\n{out[:1200]}")
        break
    path.write_bytes("".join(lines).encode("latin-1"))
    rel = path.relative_to(GIT)
    svn_target = SVN / rel
    shutil.copyfile(path, svn_target)
    print(f"[{iteration}] fixed error {code} in {func} ({rel}:{line + 1})")
