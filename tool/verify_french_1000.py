# -*- coding: utf-8 -*-
import json
from collections import Counter

def main():
    with open('questions/languages/french.json', 'r', encoding='utf-8') as f:
        data = json.load(f)

    total = len(data)
    print(f"Total French questions: {total}")
    assert total == 1000, f"Expected 1000 questions, got {total}"

    ids = [q['id'] for q in data]
    expected_ids = [f"fr_{i:04d}" for i in range(1, 1001)]
    assert ids == expected_ids, "IDs are not consecutive fr_0001 to fr_1000!"

    for q in data:
        assert len(q['options']) == 3, f"Question {q['id']} does not have 3 options"
        assert 0 <= q['answer'] <= 2, f"Question {q['id']} answer out of range: {q['answer']}"
        assert q['difficulty'] in ['easy', 'medium', 'hard', 'expert'], f"Invalid difficulty in {q['id']}"
        assert q['category'], f"Missing category in {q['id']}"
        for opt in q['options']:
            assert opt.strip(), f"Empty option in {q['id']}"
        for marker in ['Variante #', 'Cas #', 'Contexte #', 'Scénario #', 'Template #']:
            assert marker not in q['question'], f"Template marker in {q['id']}"

    texts = [q['question'].strip() for q in data]
    c = Counter(texts)
    dups = {k: v for k, v in c.items() if v > 1}
    assert len(dups) == 0, f"Found duplicates: {dups}"

    counts = Counter(q['category'] for q in data)
    print("\n--- French Category Distribution (1000 questions) ---")
    for cat, cnt in counts.most_common():
        print(f"  {cat}: {cnt} ({cnt/total*100:.1f}%)")

    diff_counts = Counter(q['difficulty'] for q in data)
    print("\n--- Difficulty Distribution ---")
    for diff, cnt in diff_counts.most_common():
        print(f"  {diff}: {cnt} ({cnt/total*100:.1f}%)")

    print("\n>>> ALL VALIDATION CHECKS PASSED 100%! ZERO DEFECTS! <<<")

if __name__ == '__main__':
    main()
