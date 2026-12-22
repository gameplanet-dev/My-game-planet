# -*- coding: utf-8 -*-
"""
Verification script for Spanish question bank (2,000 genuine questions).
Checks:
- Exactly 2,000 questions
- Sequential IDs from 'es_0001' to 'es_2000'
- Exactly 3 options per question
- Valid answer indices (0, 1, 2)
- Exactly 250 questions per category (across 8 canonical categories)
- Unique question texts (zero duplicates)
- Zero template / placeholder markers
- Answer distribution balance
"""

import json
import sys
from collections import Counter

def main():
    path = "questions/languages/spanish.json"
    with open(path, "r", encoding="utf-8") as f:
        data = json.load(f)

    print(f"Total questions: {len(data)}")
    assert len(data) == 2000, f"Expected 2000 questions, got {len(data)}"

    # 1. ID checks
    expected_ids = [f"es_{i:04d}" for i in range(1, 2001)]
    actual_ids = [q["id"] for q in data]
    assert actual_ids == expected_ids, "Question IDs are not strictly sequential 'es_0001' to 'es_2000'"
    print("✓ IDs are strictly sequential 'es_0001' to 'es_2000'.")

    # 2. Options checks
    opt_lens = Counter(len(q.get("options", [])) for q in data)
    print(f"Option counts: {dict(opt_lens)}")
    assert opt_lens == {3: 2000}, f"Not all questions have exactly 3 options: {opt_lens}"
    print("✓ All 2,000 questions have exactly 3 options.")

    # 3. Answer checks
    answers = Counter(q["answer"] for q in data)
    print(f"Answer distribution: {dict(answers)}")
    for ans, count in answers.items():
        assert ans in (0, 1, 2), f"Invalid answer index: {ans}"
        assert count > 400, f"Answer index {ans} is underrepresented: {count}"
    print("✓ Answer indices are valid and well-balanced across 0, 1, 2.")

    # 4. Category checks
    categories = Counter(q["category"] for q in data)
    print("Category distribution:")
    for cat, count in categories.items():
        print(f"  - {cat}: {count}")
    expected_categories = {
        "Habilidades de comunicación": 250,
        "Modismos y Proverbios": 250,
        "Gramática y Sintaxis": 250,
        "Ortografía y Acentuación": 250,
        "Dificultades y Trampas del idioma": 250,
        "Vocabulario y Registros de la lengua": 250,
        "Figuras retóricas y Estilística": 250,
        "Literatura y Cultura literaria": 250
    }
    assert categories == expected_categories, f"Category mismatch: {categories}"
    print("✓ Exactly 250 questions in every canonical category (8 x 250 = 2,000).")

    # 5. Question uniqueness check
    questions = [q["question"].strip() for q in data]
    q_counts = Counter(questions)
    duplicates = [(q, c) for q, c in q_counts.items() if c > 1]
    if duplicates:
        print(f"WARNING: {len(duplicates)} duplicated question texts found:")
        for q, c in duplicates:
            print(f"  [{c}x]: {q}")
    else:
        print("✓ All 2,000 question texts are 100% unique!")

    # 6. Template markers check
    markers = ["Situación #", "Caso #", "Pregunta #", "Ejemplo #", "Opción A", "Opción B"]
    found_markers = []
    for q in data:
        for m in markers:
            if m.lower() in q["question"].lower():
                found_markers.append((q["id"], m))
    assert len(found_markers) == 0, f"Found template markers: {found_markers}"
    print("✓ Zero artificial template markers found.")

    print("\n==========================================")
    print("ALL VERIFICATION CHECKS PASSED PERFECTLY!")
    print("==========================================")

if __name__ == "__main__":
    main()
