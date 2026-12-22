"""قياس حدود الشعار الفعلية قبل أي توليد — لا تخمين.

**لماذا؟** كي نضع الشعار في الأيقونة **بالوسط وبالحجم الصحيح**، لا بدّ من
معرفة أين ينتهي محتواه فعلاً. فالصورة 1024×1024 لكن الخلفية الداكنة تحيط
بالرسم بهوامش غير متساوية غالباً، والاعتماد على «المنتصف الظاهر» يُنتج
أيقونة مائلة.

فنقيس: العتبة التي تفصل الخلفية الداكنة عن الرسم المضيء، ثم مستطيل الحدود
(bounding box)، ثم نسبة المحتوى من الإطار.

وهذا القياس يخدم قرارين:
  ١) مركز الرسم الحقيقي (لنوسّطه).
  ٢) نسبة التكبير المطلوبة (كي يشغل الرسم النسبة المناسبة من الأيقونة).
"""

from __future__ import annotations

from PIL import Image

EMBLEM = r"C:\Users\Oussa\StudioProjects\GamePlanet_source_with_out_ads\assets\images\gameplanet_emblem.jpg"
LOGO = r"C:\Users\Oussa\StudioProjects\GamePlanet_source_with_out_ads\assets\images\gameplanet_logo.jpg"


def analyse(path: str, label: str, threshold: int = 42) -> None:
    img = Image.open(path).convert("RGB")
    w, h = img.size
    px = img.load()

    # ── لون الخلفية: أكثر لون تكراراً على الحدود الخارجية ─────────────────
    border: list[tuple[int, int, int]] = []
    for x in range(0, w, 4):
        border.append(px[x, 0])
        border.append(px[x, h - 1])
    for y in range(0, h, 4):
        border.append(px[0, y])
        border.append(px[w - 1, y])

    counts: dict[tuple[int, int, int], int] = {}
    for c in border:
        counts[c] = counts.get(c, 0) + 1
    bg = max(counts.items(), key=lambda kv: kv[1])[0]

    # ── مستطيل الحدود: كل بكسل يبتعد عن لون الخلفية بمقدار العتبة ────────
    min_x, min_y, max_x, max_y = w, h, -1, -1
    for y in range(0, h, 2):
        for x in range(0, w, 2):
            r, g, b = px[x, y]
            dist = (abs(r - bg[0]) + abs(g - bg[1]) + abs(b - bg[2])) / 3
            if dist > threshold:
                if x < min_x: min_x = x
                if y < min_y: min_y = y
                if x > max_x: max_x = x
                if y > max_y: max_y = y

    print(f"=== {label} ===")
    print(f"  الأبعاد      : {w}×{h}")
    print(f"  الخلفية      : rgb{bg}  ← {100 * counts[bg] / len(border):.1f}% من الحدود")
    if max_x < 0:
        print("  لم يُعثر على محتوى بالعتبة المحدَّدة.")
        print()
        return

    cw, ch = max_x - min_x, max_y - min_y
    cx, cy = (min_x + max_x) / 2, (min_y + max_y) / 2
    print(f"  مستطيل المحتوى: x [{min_x}..{max_x}] · y [{min_y}..{max_y}]")
    print(f"  حجم المحتوى  : {cw}×{ch}")
    print(f"  مركز المحتوى : ({cx:.0f}, {cy:.0f})  · مركز الصورة: ({w/2:.0f}, {h/2:.0f})")
    print(f"  إزاحة المركز : dx={cx - w/2:+.0f}  dy={cy - h/2:+.0f}")
    print(f"  نسبة المحتوى : {100 * max(cw, ch) / w:.1f}% من العرض")
    print()


if __name__ == "__main__":
    analyse(EMBLEM, "الرمز (emblem) — المرشَّح للأيقونة")
    analyse(LOGO, "الشعار الكامل (logo)")
