# -*- coding: utf-8 -*-
"""
Append Batch 08 (fin_1751 - fin_2000) to questions/finance/english.json
Completes the full 2,000-question English Finance catalog.
"""
import json
import os
import sys

sys.path.append(os.path.dirname(os.path.abspath(__file__)))

import part_en_fin_08_a as a
import part_en_fin_08_b as b
import part_en_fin_08_c as c
import part_en_fin_08_d as d
import part_en_fin_08_e as e

batch_08 = a.questions + b.questions + c.questions + d.questions + e.questions
print(f"Loaded {len(batch_08)} questions for Batch 08.")

# Load Arabic reference
with open("questions/finance/arabic.json", "r", encoding="utf-8") as f:
    arabic_qs = json.load(f)

ar_map = {q["id"]: q for q in arabic_qs}

errors = []
ids_seen = set()

for i, q in enumerate(batch_08):
    qid = q.get("id")
    if not qid:
        errors.append(f"Index {i} has no id")
        continue
    if qid in ids_seen:
        errors.append(f"Duplicate id {qid}")
    ids_seen.add(qid)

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
    for err in errors[:20]:
        print("  -", err)
    sys.exit(1)

print("Batch 08 Parity Verified 100%!")

# Load existing english.json
en_path = "questions/finance/english.json"
with open(en_path, "r", encoding="utf-8") as f:
    existing_en = json.load(f)

print(f"Existing questions in english.json: {len(existing_en)}")

# Combine
combined = existing_en + batch_08

# Ensure exactly 2000 and sequential order
assert len(combined) == 2000, f"Expected 2000 questions, got {len(combined)}"
for idx, q in enumerate(combined):
    expected_id = f"fin_{idx+1:04d}"
    assert q["id"] == expected_id, f"Expected {expected_id}, got {q['id']} at index {idx}"

with open(en_path, "w", encoding="utf-8") as f:
    json.dump(combined, f, ensure_ascii=False, indent=2)

print(f"SUCCESS! Perfectly saved {len(combined)} questions to {en_path}!")
