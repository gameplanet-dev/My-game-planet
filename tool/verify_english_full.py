# -*- coding: utf-8 -*-
import json
from collections import Counter

def main():
    with open('questions/languages/english.json', 'r', encoding='utf-8') as f:
        data = json.load(f)

    total = len(data)
    print(f"Total questions: {total}")
    assert total == 2000, f"Expected 2000, got {total}"

    ids = [q['id'] for q in data]
    expected_ids = [f"en_{i:04d}" for i in range(1, 2001)]
    assert ids == expected_ids, "IDs are not consecutive en_0001 to en_2000!"

    for q in data:
        assert len(q['options']) == 3, f"Question {q['id']} does not have 3 options"
        assert 0 <= q['answer'] <= 2, f"Question {q['id']} answer out of range: {q['answer']}"
        assert q['difficulty'] in ['easy', 'medium', 'hard', 'expert'], f"Invalid difficulty in {q['id']}"
        assert q['category'], f"Missing category in {q['id']}"
        for opt in q['options']:
            assert opt.strip(), f"Empty option in {q['id']}"
        for marker in ['Case #', 'Context #', 'Scenario #', 'Template #', 'Variant #']:
            assert marker not in q['question'], f"Template marker in {q['id']}"

    counts = Counter(q['category'] for q in data)
    print("\n--- Final Category Distribution ---")
    for cat, cnt in counts.most_common():
        print(f"  {cat}: {cnt} ({cnt/total*100:.1f}%)")

    diff_counts = Counter(q['difficulty'] for q in data)
    print("\n--- Difficulty Distribution ---")
    for diff, cnt in diff_counts.most_common():
        print(f"  {diff}: {cnt} ({cnt/total*100:.1f}%)")

    print("\n>>> ALL VALIDATION CHECKS PASSED 100%! <<<")

if __name__ == '__main__':
    main()
