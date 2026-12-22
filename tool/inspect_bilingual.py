# -*- coding: utf-8 -*-
"""
Utility to inspect both Arabic and English questions side by side.
Usage: python -X utf8 tool/inspect_bilingual.py 0 25
"""
import json
import sys

start = int(sys.argv[1]) if len(sys.argv) > 1 else 0
count = int(sys.argv[2]) if len(sys.argv) > 2 else 25

with open('questions/finance/arabic.json', 'r', encoding='utf-8') as f:
    ar_qs = json.load(f)

with open('questions/finance/english.json', 'r', encoding='utf-8') as f:
    en_qs = json.load(f)

for ar, en in zip(ar_qs[start:start+count], en_qs[start:start+count]):
    qid = ar['id']
    diff = ar['difficulty']
    ans = ar['answer']
    print(f"=== {qid} | diff={diff} | ans={ans} ===")
    print(f"AR: {ar['question']}")
    for idx, opt in enumerate(ar['options']):
        marker = "(*)" if idx == ans else "   "
        print(f"   {marker} [{idx}] {opt}")
    print(f"EN: {en['question']}")
    for idx, opt in enumerate(en['options']):
        marker = "(*)" if idx == ans else "   "
        print(f"   {marker} [{idx}] {opt}")
    print()
