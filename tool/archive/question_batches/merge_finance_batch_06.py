# -*- coding: utf-8 -*-
"""Merge and append Finance Batch 06 (fin_1251 - fin_1500) to questions/finance/arabic.json"""

import json
import os
import random

import part_fin_06_a as pA
import part_fin_06_b as pB
import part_fin_06_c as pC
import part_fin_06_d as pD
import part_fin_06_e as pE

batch_questions = []
batch_questions.extend(pA.questions)
batch_questions.extend(pB.questions)
batch_questions.extend(pC.questions)
batch_questions.extend(pD.questions)
batch_questions.extend(pE.questions)

print(f"Total Batch 06 questions: {len(batch_questions)}")
assert len(batch_questions) == 250, f"Expected 250, got {len(batch_questions)}"

# Verify IDs are fin_1251 to fin_1500
expected_ids = [f"fin_{i:04d}" for i in range(1251, 1501)]
actual_ids = [q["id"] for q in batch_questions]
assert actual_ids == expected_ids, "IDs do not match expected range!"

# Balance answers across 0, 1, 2 to achieve perfect overall balance
# Current total: {0: 417, 1: 417, 2: 416} -> + {0: 83, 1: 83, 2: 84} = {0: 500, 1: 500, 2: 500}
target_answers = [0] * 83 + [1] * 83 + [2] * 84
rng = random.Random(606)
rng.shuffle(target_answers)

balanced_batch = []
for idx, q in enumerate(batch_questions):
    old_ans = q["answer"]
    correct_option = q["options"][old_ans]
    wrong_options = [opt for i, opt in enumerate(q["options"]) if i != old_ans]
    
    desired_ans = target_answers[idx]
    new_options = [None, None, None]
    new_options[desired_ans] = correct_option
    
    w_idx = 0
    for i in range(3):
        if new_options[i] is None:
            new_options[i] = wrong_options[w_idx]
            w_idx += 1
            
    q_copy = dict(q)
    q_copy["options"] = new_options
    q_copy["answer"] = desired_ans
    balanced_batch.append(q_copy)

# Verify balanced answers
ans_counts = {0: 0, 1: 0, 2: 0}
for q in balanced_batch:
    ans_counts[q["answer"]] += 1
print(f"Batch 06 balanced answer distribution: {ans_counts}")

# Load existing arabic.json
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
json_path = os.path.join(ROOT, "questions", "finance", "arabic.json")

with open(json_path, "r", encoding="utf-8") as f:
    existing = json.load(f)

print(f"Existing questions before append: {len(existing)}")
assert len(existing) == 1250

combined = existing + balanced_batch
print(f"Total questions after append: {len(combined)}")
assert len(combined) == 1500

# Verify full list
all_ids = [q["id"] for q in combined]
assert len(set(all_ids)) == 1500
assert all_ids[0] == "fin_0001"
assert all_ids[-1] == "fin_1500"

all_texts = [q["question"] for q in combined]
assert len(set(all_texts)) == 1500, f"Duplicate found! Unique: {len(set(all_texts))}"

# Overall answer distribution
overall_counts = {0: 0, 1: 0, 2: 0}
for q in combined:
    overall_counts[q["answer"]] += 1
print(f"Overall answer distribution (1,500 Qs): {overall_counts}")
assert overall_counts == {0: 500, 1: 500, 2: 500}, "Overall distribution is not perfectly balanced!"

# Save to file
with open(json_path, "w", encoding="utf-8") as f:
    json.dump(combined, f, ensure_ascii=False, indent=2)

print(f"Successfully saved 1,500 questions to {json_path}")
