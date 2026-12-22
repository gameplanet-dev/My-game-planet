# -*- coding: utf-8 -*-
"""
Reusable utility to verify any part against arabic.json
Usage: python -X utf8 tool/verify_part.py part_en_fin_02_a
"""
import importlib
import json
import os
import sys

if len(sys.argv) < 2:
    print("Please specify module name to verify, e.g. part_en_fin_02_a")
    sys.exit(1)

mod_name = sys.argv[1]
sys.path.append(os.path.dirname(os.path.abspath(__file__)))

mod = importlib.import_module(mod_name)
questions = getattr(mod, "questions", None)

if questions is None:
    print(f"Error: {mod_name} does not export 'questions' list.")
    sys.exit(1)

with open("questions/finance/arabic.json", "r", encoding="utf-8") as f:
    arabic_qs = json.load(f)

ar_map = {q["id"]: q for q in arabic_qs}

errors = []
print(f"Checking {len(questions)} questions in {mod_name}...")

for i, q in enumerate(questions):
    qid = q.get("id")
    if not qid:
        errors.append(f"Index {i} has no id")
        continue
    if qid not in ar_map:
        errors.append(f"{qid} not found in arabic.json")
        continue

    ar = ar_map[qid]
    if q.get("answer") != ar.get("answer"):
        errors.append(f"{qid} answer mismatch: EN={q.get('answer')} vs AR={ar.get('answer')}")
    if q.get("difficulty") != ar.get("difficulty"):
        errors.append(f"{qid} difficulty mismatch: EN={q.get('difficulty')} vs AR={ar.get('difficulty')}")
    opts = q.get("options", [])
    if len(opts) != 3:
        errors.append(f"{qid} has {len(opts)} options, expected 3")
    if len(set(opts)) != 3:
        errors.append(f"{qid} has duplicate options: {opts}")
    for o in opts:
        if not o or not str(o).strip():
            errors.append(f"{qid} has empty option string")
    if not q.get("question", "").strip():
        errors.append(f"{qid} has empty question text")

if errors:
    print(f"FAILED with {len(errors)} errors:")
    for e in errors[:25]:
        print("  *", e)
    sys.exit(1)
else:
    print(f"PASS! All {len(questions)} questions in {mod_name} have 100% parity with arabic.json.")
