# -*- coding: utf-8 -*-
"""Helper to view a slice of Arabic questions"""
import sys
import json

start = int(sys.argv[1]) if len(sys.argv) > 1 else 0
count = int(sys.argv[2]) if len(sys.argv) > 2 else 10

with open('questions/finance/arabic.json', 'r', encoding='utf-8') as f:
    data = json.load(f)

for q in data[start : start + count]:
    print(f"ID: {q['id']} | Diff: {q['difficulty']} | Ans: {q['answer']}")
    print(f"Q: {q['question']}")
    for i, opt in enumerate(q['options']):
        mark = "(*)" if i == q['answer'] else "   "
        print(f"  {mark} [{i}] {opt}")
    print("-" * 50)
