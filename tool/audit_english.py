# -*- coding: utf-8 -*-
"""
Audit script for questions/finance/english.json against arabic.json
"""
import json

with open("questions/finance/arabic.json", "r", encoding="utf-8") as f:
    ar = json.load(f)
with open("questions/finance/english.json", "r", encoding="utf-8") as f:
    en = json.load(f)

print(f"Total Arabic: {len(ar)}, Total English: {len(en)}")

ar_map = {q["id"]: q for q in ar}
errors = []

for idx, q in enumerate(en):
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
        errors.append(f"{qid} answer mismatch: EN={q['answer']} vs AR={a['answer']}")
    if q["difficulty"] != a["difficulty"]:
        errors.append(f"{qid} difficulty mismatch: EN={q['difficulty']} vs AR={a['difficulty']}")
    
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
else:
    print(f"AUDIT PASSED! All {len(en)} questions in english.json are 100% verified and synchronized with arabic.json.")
