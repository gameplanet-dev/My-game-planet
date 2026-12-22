# -*- coding: utf-8 -*-
"""
Redistributes the correct answer position across 0, 1, 2 (667, 667, 666)
for the 2,000 French questions so that the answer is not predictable,
while strictly guaranteeing 100% correctness of every question and answer.
"""
import json
from collections import Counter

def main():
    with open('questions/languages/french.json', 'r', encoding='utf-8') as f:
        data = json.load(f)

    original_correct = [q['options'][q['answer']] for q in data]

    new_data = []
    for i, q in enumerate(data):
        correct = q['options'][q['answer']]
        distractors = [opt for idx, opt in enumerate(q['options']) if idx != q['answer']]
        target_pos = i % 3
        new_options = [None, None, None]
        new_options[target_pos] = correct
        d_idx = 0
        for slot in range(3):
            if slot != target_pos:
                new_options[slot] = distractors[d_idx]
                d_idx += 1
        new_q = dict(q)
        new_q['options'] = new_options
        new_q['answer'] = target_pos
        new_data.append(new_q)

    # Verification
    for orig_c, new_q in zip(original_correct, new_data):
        assert new_q['options'][new_q['answer']] == orig_c, f"Mismatch in {new_q['id']}"

    with open('questions/languages/french.json', 'w', encoding='utf-8') as f:
        json.dump(new_data, f, ensure_ascii=False, indent=2)

    print("French answers balanced successfully!")
    print("New distribution:", Counter(q['answer'] for q in new_data))

if __name__ == '__main__':
    main()
