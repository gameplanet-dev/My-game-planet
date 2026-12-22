# -*- coding: utf-8 -*-
import json

with open('questions/languages/english.json', 'r', encoding='utf-8') as f:
    data = json.load(f)

text_map = {}
for q in data:
    t = q['question'].strip()
    text_map.setdefault(t, []).append(q)

dups = {k: v for k, v in text_map.items() if len(v) > 1}
print(f"Total duplicate keys: {len(dups)}")
for k, v in dups.items():
    print(f"Key: '{k[:70]}' -> IDs: {[x['id'] for x in v]}")
