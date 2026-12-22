# -*- coding: utf-8 -*-
"""Merge and balance Finance Batch 01 (fin_0001 - fin_0250)"""

import json
import os
import random

# Import parts
import init_finance_batch_01 as pA
import part_fin_01_b as pB
import part_fin_01_c as pC
import part_fin_01_d as pD
import part_fin_01_e as pE

all_questions = []
all_questions.extend(pA.questions)
all_questions.extend(pB.questions)
all_questions.extend(pC.questions)
all_questions.extend(pD.questions)
all_questions.extend(pE.questions)

print(f"Total merged questions: {len(all_questions)}")
assert len(all_questions) == 250, f"Expected 250, got {len(all_questions)}"

# Let's balance answers across 0, 1, 2 cleanly
# Desired target: roughly 83, 83, 84
target_answers = [0] * 83 + [1] * 83 + [2] * 84
# Deterministic shuffle with seed for reproducibility
rng = random.Random(42)
rng.shuffle(target_answers)

balanced_questions = []
for idx, q in enumerate(all_questions):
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
    balanced_questions.append(q_copy)

# Verify
ans_counts = {0: 0, 1: 0, 2: 0}
for q in balanced_questions:
    ans_counts[q["answer"]] += 1

print(f"Balanced answer distribution: {ans_counts}")

# Save to questions/finance/arabic.json
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
out_path = os.path.join(ROOT, "questions", "finance", "arabic.json")

with open(out_path, "w", encoding="utf-8") as f:
    json.dump(balanced_questions, f, ensure_ascii=False, indent=2)

print(f"Saved {len(balanced_questions)} questions to {out_path}")
