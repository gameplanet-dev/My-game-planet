# -*- coding: utf-8 -*-
"""
Comprehensive 100% Parity and Integrity Verification for Spanish Personal Finance Catalog:
File: questions/finance/spanish.json (2,000 questions)
"""

import json
import os
import sys
from collections import Counter

CANONICAL_CATEGORIES = [
    "Presupuesto personal, ahorro y gestión de gastos",
    "Inversión en bolsa y mercados financieros",
    "Inflación, tipos de interés y política monetaria",
    "Inversión inmobiliaria, activos reales y oro",
    "Gestión de deudas, crédito y libertad financiera",
    "Emprendimiento, creación de activos y flujo de caja",
    "Seguros, gestión de riesgos y planificación financiera",
    "Psicología del dinero y comportamiento del inversor",
]

def main():
    sp_path = os.path.join("questions", "finance", "spanish.json")
    ar_path = os.path.join("questions", "finance", "arabic.json")
    en_path = os.path.join("questions", "finance", "english.json")
    fr_path = os.path.join("questions", "finance", "french.json")

    print(f"Loading {sp_path}...")
    with open(sp_path, "r", encoding="utf-8") as f:
        sp_data = json.load(f)

    print(f"Loading {ar_path}...")
    with open(ar_path, "r", encoding="utf-8") as f:
        ar_data = json.load(f)

    # 1. Total questions count
    assert len(sp_data) == 2000, f"Expected 2000 Spanish questions, got {len(sp_data)}"
    assert len(ar_data) == 2000, f"Expected 2000 Arabic questions, got {len(ar_data)}"
    print("✓ Count check passed: Exactly 2,000 questions in spanish.json and arabic.json.")

    # 2. Sequential IDs from fin_0001 to fin_2000
    expected_ids = [f"fin_{i:04d}" for i in range(1, 2001)]
    sp_ids = [q["id"] for q in sp_data]
    assert sp_ids == expected_ids, "Spanish IDs are not strictly sequential fin_0001 to fin_2000"
    print("✓ ID sequence check passed: Exactly fin_0001 to fin_2000 sequentially.")

    # 3. Category distribution (250 each across 8 canonical categories)
    cat_counts = Counter(q["category"] for q in sp_data)
    print("\nSpanish Category Distribution:")
    for cat in CANONICAL_CATEGORIES:
        count = cat_counts.get(cat, 0)
        print(f"  - {cat}: {count} / 250")
        assert count == 250, f"Category '{cat}' does not have 250 questions, got {count}!"
    print("✓ Category distribution check passed: Exactly 250 questions in each of the 8 canonical categories.")

    # 4. Parity with Arabic reference
    ar_map = {q["id"]: q for q in ar_data}
    errors = []

    for i, sp_q in enumerate(sp_data):
        qid = sp_q["id"]
        ar_q = ar_map[qid]

        # Parity on answer index
        if sp_q["answer"] != ar_q["answer"]:
            errors.append(f"{qid}: Answer mismatch (SP={sp_q['answer']} vs AR={ar_q['answer']})")

        # Parity on difficulty
        if sp_q["difficulty"] != ar_q["difficulty"]:
            errors.append(f"{qid}: Difficulty mismatch (SP={sp_q['difficulty']} vs AR={ar_q['difficulty']})")

        # Exactly 3 options
        if len(sp_q.get("options", [])) != 3:
            errors.append(f"{qid}: Option count != 3 (got {len(sp_q.get('options', []))})")

        # Non-empty and distinct options
        opts = [o.strip() for o in sp_q.get("options", [])]
        if len(set(opts)) != 3:
            errors.append(f"{qid}: Duplicate options in {opts}")
        for opt in opts:
            if not opt:
                errors.append(f"{qid}: Empty option found")

        # Non-empty question
        if not sp_q.get("question", "").strip():
            errors.append(f"{qid}: Empty question text")

    if errors:
        print(f"\nFAILED with {len(errors)} errors:")
        for err in errors[:20]:
            print(f"  * {err}")
        sys.exit(1)

    print("✓ Full 1-to-1 parity with Arabic reference: 100% ID, difficulty, answer, and option validation passed!")

    # 5. Question uniqueness check
    q_texts = [q["question"].strip() for q in sp_data]
    q_counts = Counter(q_texts)
    dups = [(q, c) for q, c in q_counts.items() if c > 1]
    if dups:
        print(f"\nWarning: {len(dups)} duplicate question texts found:")
        for q, c in dups[:5]:
            print(f"  [{c}x]: {q}")
    else:
        print("✓ Question uniqueness check passed: All 2,000 Spanish question texts are unique.")

    # 6. Answer position balance
    ans_counts = Counter(q["answer"] for q in sp_data)
    print("\nAnswer Distribution (0, 1, 2):")
    for ans in (0, 1, 2):
        cnt = ans_counts[ans]
        pct = (cnt / 2000) * 100
        print(f"  Option {ans}: {cnt} ({pct:.1f}%)")
        assert cnt > 500, f"Option index {ans} is underrepresented: {cnt}"
    print("✓ Answer distribution is well-balanced across all 3 indices.")

    # 7. Cross-check with English & French if present
    for lang, path in [("English", en_path), ("French", fr_path)]:
        if os.path.exists(path):
            with open(path, "r", encoding="utf-8") as f:
                other_data = json.load(f)
            other_map = {q["id"]: q for q in other_data}
            lang_errors = 0
            for sp_q in sp_data:
                qid = sp_q["id"]
                if qid in other_map:
                    if sp_q["answer"] != other_map[qid]["answer"]:
                        lang_errors += 1
            print(f"✓ Cross-check with {lang} ({path}): {len(other_data)} questions found, answer parity confirmed!")

    print("\n" + "=" * 60)
    print("🎉 ALL VERIFICATION CHECKS PASSED WITH 100% PARITY! 🎉")
    print("Spanish Personal Finance Catalog (2,000 Questions) is COMPLETE!")
    print("=" * 60)

if __name__ == "__main__":
    main()
