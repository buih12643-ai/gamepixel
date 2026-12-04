"""Kiểm tra tĩnh nhẹ cho GDScript (KHÔNG thay thế việc chạy Godot): thụt lề, ngoặc, res://, tham chiếu hàm/hằng liên script."""
import os
import re
import sys

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
errors = []
warns = []


def gd_files():
    for dp, _, fs in os.walk(ROOT):
        if "/.git" in dp:
            continue
        for f in fs:
            if f.endswith(".gd"):
                yield os.path.join(dp, f)


def symbols(path):
    src = open(path, encoding="utf-8").read()
    funcs = set(re.findall(r"^\s*(?:static\s+)?func\s+([A-Za-z_]\w*)", src, re.M))
    consts = set(re.findall(r"^\s*const\s+([A-Za-z_]\w*)", src, re.M))
    vars_ = set(re.findall(r"^\s*(?:static\s+)?var\s+([A-Za-z_]\w*)", src, re.M))
    sigs = set(re.findall(r"^\s*signal\s+([A-Za-z_]\w*)", src, re.M))
    return funcs, consts, vars_, sigs


def strip_strings(line):
    out = re.sub(r'"(?:[^"\\]|\\.)*"', '""', line)
    out = re.sub(r"'(?:[^'\\]|\\.)*'", "''", out)
    return out.split("#")[0]


files = list(gd_files())
sym = {os.path.relpath(p, ROOT): symbols(p) for p in files}

for p in files:
    rel = os.path.relpath(p, ROOT)
    src = open(p, encoding="utf-8").read()
    lines = src.split("\n")
    depth = {"(": 0, "[": 0, "{": 0}
    for i, raw in enumerate(lines, 1):
        if re.match(r"^ +\S", raw):
            errors.append("%s:%d: thụt lề bằng dấu cách" % (rel, i))
        if "\t " in raw.lstrip("\t")[:0] + raw[: len(raw) - len(raw.lstrip("\t"))] and False:
            pass
        ln = strip_strings(raw)
        for ch in ln:
            if ch in "([{":
                depth[ch] += 1
            elif ch in ")]}":
                depth[{")": "(", "]": "[", "}": "{"}[ch]] -= 1
    if any(v != 0 for v in depth.values()):
        errors.append("%s: ngoặc không cân bằng %s" % (rel, depth))
    # res:// tồn tại
    for m in re.finditer(r'"(res://[^"]+)"', src):
        path = m.group(1)
        if "%" in path or "{" in path:
            continue
        if not os.path.exists(os.path.join(ROOT, path[6:])):
            errors.append("%s: thiếu tài nguyên %s" % (rel, path))
    # const X := preload("...")
    alias = {}
    for m in re.finditer(r'^const\s+(\w+)\s*:?=\s*preload\("res://([^"]+)"\)', src, re.M):
        alias[m.group(1)] = m.group(2)
    for a, tgt in alias.items():
        if tgt not in sym:
            continue
        funcs, consts, vars_, sigs = sym[tgt]
        for m in re.finditer(r"\b%s\.([A-Za-z_]\w*)" % a, src):
            n = m.group(1)
            if n not in funcs and n not in consts and n not in vars_ and n not in sigs and n != "new":
                errors.append("%s: %s.%s không tồn tại trong %s" % (rel, a, n, tgt))
    # lambda nhiều dòng làm đối số
    for i, raw in enumerate(lines, 1):
        if re.search(r"\bfunc\(.*\):\s*$", raw) and not raw.strip().startswith("func "):
            warns.append("%s:%d: lambda nhiều dòng (kiểm tra cú pháp)" % (rel, i))

# autoload GameState
gs = symbols(os.path.join(ROOT, "scripts/autoload/game_state.gd"))
for p in files:
    rel = os.path.relpath(p, ROOT)
    src = open(p, encoding="utf-8").read()
    for m in re.finditer(r"\bGameState\.([A-Za-z_]\w*)", src):
        n = m.group(1)
        if n not in gs[0] and n not in gs[1] and n not in gs[2] and n not in gs[3]:
            errors.append("%s: GameState.%s không tồn tại" % (rel, n))

for w in warns:
    print("CẢNH BÁO", w)
for e in errors:
    print("LỖI", e)
print("Đã kiểm tra %d file .gd: %d lỗi, %d cảnh báo" % (len(files), len(errors), len(warns)))
sys.exit(1 if errors else 0)
