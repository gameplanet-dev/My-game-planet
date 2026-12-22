# -*- coding: utf-8 -*-
import json
from collections import Counter

with open('questions/languages/french.json', 'r', encoding='utf-8') as f:
    data = json.load(f)

template_markers = ['Variante #', 'Cas #', 'Contexte #', 'Scénario #', 'Situation #', '#']
clean = [q for q in data if not any(m in q['question'] for m in template_markers)]
texts = [q['question'].strip() for q in clean]
c = Counter(texts)

print(f"Total clean questions: {len(clean)}")
print(f"Unique question texts: {len(c)}")
print("Most common question texts:")
for t, cnt in c.most_common(15):
    print(f"  '{t}': {cnt} times")
