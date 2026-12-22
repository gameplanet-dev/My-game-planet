# -*- coding: utf-8 -*-
import json
from collections import Counter

def main():
    with open('questions/languages/french.json', 'r', encoding='utf-8') as f:
        data = json.load(f)

    total = len(data)
    print(f"Total French questions: {total}")
    assert total == 2000, f"Expected 2000 questions, got {total}"

    ids = [q['id'] for q in data]
    expected_ids = [f"fr_{i:04d}" for i in range(1, 2001)]
    assert ids == expected_ids, "IDs are not consecutive fr_0001 to fr_2000!"

    canonical_categories = [
        'Compétences de communication',
        'Expressions idiomatiques & Proverbes',
        'Grammaire & Syntaxe',
        'Orthographe & Accords',
        'Difficultés & Pièges de la langue',
        'Vocabulaire & Registres de langue',
        'Figures de style & Rhétorique',
        'Littérature & Culture littéraire'
    ]

    for q in data:
        assert len(q['options']) == 3, f"Question {q['id']} does not have 3 options"
        assert 0 <= q['answer'] <= 2, f"Question {q['id']} answer out of range: {q['answer']}"
        assert q['difficulty'] in ['easy', 'medium', 'hard', 'expert'], f"Invalid difficulty in {q['id']}"
        assert q['category'] in canonical_categories, f"Invalid category {q['category']} in {q['id']}"
        for opt in q['options']:
            assert opt.strip(), f"Empty option in {q['id']}"
        for marker in ['Variante #', 'Cas #', 'Contexte #', 'Scénario #', 'Template #', 'Option 1', 'Option 2']:
            assert marker not in q['question'], f"Template marker in {q['id']}"

    # De-duplication check
    texts = [q['question'].strip().lower() for q in data]
    c = Counter(texts)
    dups = {k: v for k, v in c.items() if v > 1}
    assert len(dups) == 0, f"Found {len(dups)} duplicate question texts: {list(dups.keys())[:5]}"

    # Exact category distribution check
    counts = Counter(q['category'] for q in data)
    print("\n--- French Category Distribution (Target: 250 each) ---")
    for cat in canonical_categories:
        cnt = counts[cat]
        print(f"  {cat}: {cnt} / 250 ({cnt/total*100:.1f}%)")
        assert cnt == 250, f"Category '{cat}' does not have 250 questions, got {cnt}!"

    # Difficulty distribution
    diff_counts = Counter(q['difficulty'] for q in data)
    print("\n--- Difficulty Distribution ---")
    for diff, cnt in diff_counts.most_common():
        print(f"  {diff}: {cnt} ({cnt/total*100:.1f}%)")

    # Answer distribution
    ans_counts = Counter(q['answer'] for q in data)
    print("\n--- Answer Position Distribution ---")
    for ans, cnt in sorted(ans_counts.items()):
        print(f"  Option index {ans}: {cnt} ({cnt/total*100:.1f}%)")

    print("\n>>> ALL VALIDATION CHECKS PASSED 100%! EXACTLY 2000 GENUINE FRENCH QUESTIONS! <<<")

if __name__ == '__main__':
    main()
