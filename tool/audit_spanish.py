# -*- coding: utf-8 -*-
"""
Audit script for questions/finance/spanish.json against arabic.json
"""
import json
import os
import sys

es_path = "questions/finance/spanish.json"
if not os.path.exists(es_path):
    print(f"{es_path} does not exist yet.")
    sys.exit(0)

with open("questions/finance/arabic.json", "r", encoding="utf-8") as f:
    ar = json.load(f)
with open(es_path, "r", encoding="utf-8") as f:
    es = json.load(f)

print(f"Total Arabic: {len(ar)}, Total Spanish: {len(es)}")

ar_map = {q["id"]: q for q in ar}
errors = []

for idx, q in enumerate(es):
    qid = q.get("id")
    expected_id = f"fin_{idx+1:04d}"
    if qid != expected_id:
        errors.append(f"Index {idx}: expected ID {expected_id}, got {qid}")
        continue
    
    if qid not in ar_map:
        errors.append(f"{qid} not found in arabic.json")
        continue

    a = ar_map[qid]
    if q["answer"] != a["answer"]:
        errors.append(f"{qid} answer mismatch: ES={q['answer']} vs AR={a['answer']}")
    if q["difficulty"] != a["difficulty"]:
        errors.append(f"{qid} difficulty mismatch: ES={q['difficulty']} vs AR={a['difficulty']}")
    
    opts = q.get("options", [])
    if len(opts) != 3:
        errors.append(f"{qid} has {len(opts)} options, expected 3")
    if len(set(opts)) != 3:
        errors.append(f"{qid} has duplicate options: {opts}")
    if not q.get("question", "").strip():
        errors.append(f"{qid} has empty question")
    for opt in opts:
        if not opt or not str(opt).strip():
            errors.append(f"{qid} has empty option")

if errors:
    print(f"FAILED with {len(errors)} errors:")
    for err in errors[:20]:
        print("  -", err)
    sys.exit(1)
else:
    print(f"AUDIT PASSED! All {len(es)} questions in spanish.json are 100% verified and synchronized with arabic.json.")
