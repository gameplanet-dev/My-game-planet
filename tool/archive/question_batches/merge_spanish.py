# -*- coding: utf-8 -*-
"""Merge all Spanish finance parts into questions/finance/spanish.json and verify."""

import importlib
import json
import os
import sys

PARTS = [
    # Batch 01
    "part_es_fin_01_a",
    "part_es_fin_01_b",
    "part_es_fin_01_c",
    "part_es_fin_01_d",
    "part_es_fin_01_e",
    # Batch 02
    "part_es_fin_02_a",
    "part_es_fin_02_b",
    "part_es_fin_02_c",
    "part_es_fin_02_d",
    "part_es_fin_02_e",
    # Batch 03
    "part_es_fin_03_a",
    "part_es_fin_03_b",
    "part_es_fin_03_c",
    "part_es_fin_03_d",
    "part_es_fin_03_e",
    # Batch 04
    "part_es_fin_04_a",
    "part_es_fin_04_b",
    "part_es_fin_04_c",
    "part_es_fin_04_d",
    "part_es_fin_04_e",
    # Batch 05
    "part_es_fin_05_a",
    "part_es_fin_05_b",
    "part_es_fin_05_c",
    "part_es_fin_05_d",
    "part_es_fin_05_e",
    # Batch 06
    "part_es_fin_06_a",
    "part_es_fin_06_b",
    "part_es_fin_06_c",
    "part_es_fin_06_d",
    "part_es_fin_06_e",
    # Batch 07
    "part_es_fin_07_a",
    "part_es_fin_07_b",
    "part_es_fin_07_c",
    "part_es_fin_07_d",
    "part_es_fin_07_e",
    # Batch 08
    "part_es_fin_08_a",
    "part_es_fin_08_b",
    "part_es_fin_08_c",
    "part_es_fin_08_d",
    "part_es_fin_08_e",
]

def main():
    sys.path.insert(0, os.path.join(os.path.dirname(__file__)))
    all_questions = []
    seen_ids = set()

    for part_name in PARTS:
        try:
            mod = importlib.import_module(part_name)
            part_qs = getattr(mod, "questions", [])
            print(f"Loaded {len(part_qs)} questions from {part_name}")
            for q in part_qs:
                qid = q["id"]
                if qid in seen_ids:
                    print(f"ERROR: Duplicate question ID {qid}")
                    sys.exit(1)
                seen_ids.add(qid)
                all_questions.append(q)
        except ModuleNotFoundError:
            print(f"Skipping {part_name} (not found yet)")
            break

    out_path = os.path.join("questions", "finance", "spanish.json")
    os.makedirs(os.path.dirname(out_path), exist_ok=True)

    with open(out_path, "w", encoding="utf-8") as f:
        json.dump(all_questions, f, ensure_ascii=False, indent=2)

    print(f"\nSuccessfully wrote {len(all_questions)} questions to {out_path}")

if __name__ == "__main__":
    main()
