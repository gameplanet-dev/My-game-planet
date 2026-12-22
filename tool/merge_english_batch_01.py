# -*- coding: utf-8 -*-
"""
Merge Parts A-E of English Batch 01 (fin_0001 - fin_0250) and audit against Arabic source.
Saves to questions/finance/english.json
"""
import json
import os
import sys

sys.path.append(os.path.dirname(os.path.abspath(__file__)))

import part_en_fin_01_a as a
import part_en_fin_01_b as b
import part_en_fin_01_c as c
import part_en_fin_01_d as d
import part_en_fin_01_e as e

all_questions = a.questions + b.questions + c.questions + d.questions + e.questions
print(f"Total English questions loaded: {len(all_questions)}")

# Load Arabic reference
with open("questions/finance/arabic.json", "r", encoding="utf-8") as f:
    arabic_qs = json.load(f)

arabic_map = {q["id"]: q for q in arabic_qs}

errors = []
ids_seen = set()

for i, q in enumerate(all_questions):
    qid = q.get("id")
    if not qid:
        errors.append(f"Question at index {i} has no id")
        continue
    if qid in ids_seen:
        errors.append(f"Duplicate id {qid}")
    ids_seen.add(qid)

    if qid not in arabic_map:
        errors.append(f"ID {qid} not found in arabic.json")
        continue

    ar_q = arabic_map[qid]

    if q.get("answer") != ar_q.get("answer"):
        errors.append(f"Answer mismatch in {qid}: EN has {q.get('answer')}, AR has {ar_q.get('answer')}")

    if q.get("difficulty") != ar_q.get("difficulty"):
        errors.append(f"Difficulty mismatch in {qid}: EN has {q.get('difficulty')}, AR has {ar_q.get('difficulty')}")

    opts = q.get("options", [])
    if len(opts) != 3:
        errors.append(f"{qid} does not have exactly 3 options (has {len(opts)})")
    if len(set(opts)) != len(opts):
        errors.append(f"{qid} has duplicate options: {opts}")
    for opt in opts:
        if not opt or not str(opt).strip():
            errors.append(f"{qid} has empty option")

    if not q.get("question", "").strip():
        errors.append(f"{qid} has empty question text")

if errors:
    print(f"FAILED with {len(errors)} errors:")
    for err in errors[:20]:
        print("  -", err)
    sys.exit(1)

print("PARITY AUDIT PASSED 100%!")

# Save to questions/finance/english.json
os.makedirs("questions/finance", exist_ok=True)
with open("questions/finance/english.json", "w", encoding="utf-8") as f:
    json.dump(all_questions, f, ensure_ascii=False, indent=2)

print(f"Successfully saved {len(all_questions)} questions to questions/finance/english.json")
