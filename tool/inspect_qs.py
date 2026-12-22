# -*- coding: utf-8 -*-
import json
import sys

start = int(sys.argv[1]) if len(sys.argv) > 1 else 1000
count = int(sys.argv[2]) if len(sys.argv) > 2 else 50

with open('questions/finance/arabic.json', 'r', encoding='utf-8') as f:
    qs = json.load(f)

for q in qs[start:start+count]:
    print(f"{q['id']} | diff={q['difficulty']} | ans={q['answer']} | Q: {q['question']}")
    for idx, opt in enumerate(q['options']):
        marker = "(*)" if idx == q['answer'] else "   "
        print(f"   {marker} [{idx}] {opt}")
