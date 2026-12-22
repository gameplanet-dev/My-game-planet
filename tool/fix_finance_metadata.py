# -*- coding: utf-8 -*-
"""Ensure category and difficulty are properly set for all 2,000 questions in arabic.json"""

import json
import os
import random

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
json_path = os.path.join(ROOT, "questions", "finance", "arabic.json")

with open(json_path, "r", encoding="utf-8") as f:
    data = json.load(f)

assert len(data) == 2000

categories = [
    (0, 250, "الميزانية الشخصية، الادخار وإدارة المصاريف"),
    (250, 500, "الاستثمار في الأسهم والأسواق المالية"),
    (500, 750, "التضخم، الفائدة والسياسة النقدية"),
    (750, 1000, "الاستثمار العقاري والأصول الحقيقية والذهب"),
    (1000, 1250, "إدارة الديون، الائتمان والحرية المالية"),
    (1250, 1500, "ريادة الأعمال، الأصول والتدفقات النقدية"),
    (1500, 1750, "التأمين، إدارة المخاطر والتخطيط المالي"),
    (1750, 2000, "سيكولوجية المال وسلوكيات المستثمرين")
]

rng = random.Random(999)

for start, end, cat_name in categories:
    diff_pool = ["easy"] * 80 + ["medium"] * 85 + ["hard"] * 85
    rng.shuffle(diff_pool)
    
    for idx, i in enumerate(range(start, end)):
        q = data[i]
        q["category"] = cat_name
        if not q.get("difficulty"):
            q["difficulty"] = diff_pool[idx]

# Save updated json
with open(json_path, "w", encoding="utf-8") as f:
    json.dump(data, f, ensure_ascii=False, indent=2)

print("Metadata updated successfully.")
