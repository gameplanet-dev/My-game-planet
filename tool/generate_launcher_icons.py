"""توليد أيقونة تشغيل Android من `gameplanet_emblem.jpg`.

**القرارات المتّفق عليها:** الرمز (emblem) · خلفية داكنة صلبة · Android فقط.

════════════════════════════════════════════════════════════════════════════
لماذا Adaptive Icons هي جوهر العمل — لا مجرّد «تبديل صورة»
════════════════════════════════════════════════════════════════════════════
المشروع كان **بلا `mipmap-anydpi-v26/` إطلاقاً**، أي أنه لا يستعمل الأيقونات
التكيّفية. والنتيجة على Android 8+ أن النظام يأخذ أيقونة PNG المسطّحة ويضعها
داخل قناع (مربّع مُدوَّر أو دائرة) **ويقصّ ما يخرج عنه**. فشعار فيه حلقات
إشارة قريبة من الحدّ كان سيُقصّ طرفه.

والأيقونة التكيّفية تحلّ هذا بنيوياً: طبقتان مستقلّتان —
  • `background`: لون/صورة تملأ 108dp كاملة (لا تُقصّ أبداً لأنها صلبة).
  • `foreground`: الصورة الرمزية داخل **منطقة آمنة قطرها 66dp من 108dp**،
    والنظام يقصّ منها ما يشاء بلا أن يفقد الرسم شيئاً مهماً.

**فالقاعدة الحاكمة: لا يخرج أي جزء مهم من الرسم عن دائرة قطرها 66/108 = 61%
من الإطار.** وهذا هو سبب ضبط الحجم أدناه، لا الرغبة في «شكل أجمل».

════════════════════════════════════════════════════════════════════════════
قيم Android الرسمية (لا اجتهاد)
════════════════════════════════════════════════════════════════════════════
  mdpi    : legacy 48  · adaptive 108 · foreground 108
  hdpi    : legacy 72  · adaptive 162 · foreground 162
  xhdpi   : legacy 96  · adaptive 216 · foreground 216
  xxhdpi  : legacy 144 · adaptive 324 · foreground 324
  xxxhdpi : legacy 192 · adaptive 432 · foreground 432

ونسبة المنطقة الآمنة ثابتة عند 66/108 في كل المقاسات، فتُحسب لا تُكتب.

**والخلفية الصلبة تُنجز عبر `colors.xml` + ملف طبقة في `mipmap-anydpi-v26`**
لا عبر صورة — وهذا مقصود: طبقة لون تُنتج ملفاً بحجم عشرات البايتات بدل
مئات الكيلوبايت، ولا تُنتج أي تشويه عند التكبير.
"""

from __future__ import annotations

import os
from PIL import Image, ImageDraw

REPO = r"C:\Users\Oussa\StudioProjects\GamePlanet_source_with_out_ads"
SRC = os.path.join(REPO, "assets", "images", "gameplanet_emblem.jpg")
RES = os.path.join(REPO, "android", "app", "src", "main", "res")

# القياس أثبت أن الخلفية هي rgb(3,14,34) وأن المحتوى مُوسَّط أصلاً.
BACKGROUND = (3, 14, 34)

# مستطيل المحتوى المقيس (من `tool/measure_icon_source.py`):
CONTENT_BOX = (134, 182, 888, 832)      # يسار، أعلى، يمين، أسفل
CONTENT_W = CONTENT_BOX[2] - CONTENT_BOX[0]   # 754
CONTENT_H = CONTENT_BOX[3] - CONTENT_BOX[1]   # 650

# ── المنطقة الآمنة: 66dp داخل 108dp ───────────────────────────────────────
SAFE_RATIO = 66 / 108

# ── منطقة الظهور المضمون داخل القناع: مربّع داخل الدائرة ──────────────────
# **لماذا لا تكفي `SAFE_RATIO` وحدها؟** لأن القناع **دائرة**، والدائرة لا
# تسع مربّعاً بحجم قطرها. مربّع ضلعه `d` يحتاج دائرة قطرها `d·√2` ليدخل
# كاملاً. فلو ملأنا المنطقة الآمنة (قطرها 66dp) بمربّع، لخرجت **زواياه**
# عن الدائرة بمقدار `66·(√2−1)/2 ≈ 13.7%` من الإطار — أي أن أطراف الرسم
# تُقصّ فعلاً. وهذا ما أثبته فحصنا: أبعد بكسل ظاهر كان 174px والمنطقة
# الآمنة نصف قطرها 132px ⇒ خرج 42px.
#
# **وقد كان الشعار مُعتمِداً على هذا:** فحصنا الأول ظنّ المحتوى يخرج لأن
# زوايا مستطيل الحدود تحسب، ثم فحصنا البكسلات الظاهرة فعلاً فظهر الخروج
# حقيقياً — لأن قصّ ملف JPEG يحوّل خلفيته الداكنة إلى بكسلات **معتمة**،
# فيصير «المحتوى» مستطيلاً ممتلئاً لا شكلاً دائرياً.
#
# فالقاعدة الصحيحة: نُحجّم الرسم بحيث يدخل **مربّعه** في دائرة المنطقة
# الآمنة ⇒ `scale = SAFE_RATIO / √2`. وهذا يترك هامشاً مقصوداً يُقلّل
# المساحة المستعملة قليلاً، لكنه يضمن ألّا يُقصّ أي جزء من الرسم في **أي**
# قناع (دائري أو مربّع مُدوَّر) — والأمان أولى من ملء الإطار.
SAFE_SQUARE_RATIO = SAFE_RATIO / (2 ** 0.5)

# الكثافات: (اسم المجلد، مقاس legacy، مقاس adaptive الكامل)
DENSITIES: list[tuple[str, int, int]] = [
    ("mdpi", 48, 108),
    ("hdpi", 72, 162),
    ("xhdpi", 96, 216),
    ("xxhdpi", 144, 324),
    ("xxxhdpi", 192, 432),
]


def load_source() -> Image.Image:
    img = Image.open(SRC).convert("RGB")
    return img.crop(CONTENT_BOX)            # نقطع الهوامش الزائدة


def round_icon(src: Image.Image, size: int) -> Image.Image:
    """أيقونة legacy مسطّحة مربّعة — وهي ما يستعمله كل إصدار قبل Android 8."""
    return src.resize((size, size), Image.LANCZOS)


def adaptive_foreground(src: Image.Image, size: int) -> Image.Image:
    """الطبقة الأمامية بمقاس 108dp كاملاً، والرسم داخلها بحجم الدائرة الآمنة.

    **الشرط الذي يحكم الحجم هنا:** ألّا يُقصّ أي جزء من الرسم في **أي** قناع.
    والقناع دائرة (أو مربّع مُدوَّر بفتحة أوسع قليلاً)، والدائرة لا تسع مربّعاً
    بقطرها. فلا بدّ أن يدخل **مربّع** الرسم داخل الدائرة، وهذا يفرض
    `SAFE_RATIO / √2` كما شرحناه عند التعريف.

    **والتوسيط مقصود ولا يُصحَّح:** القياس أعطى انحراف مركز (−1,−5) بكسل على
    1024 — أي 0.1% و0.5%. تصحيحه أدقّ من خطأ القناع نفسه، فتضييعه عبث.
    """
    canvas = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    inner = max(1, round(size * SAFE_SQUARE_RATIO))

    # نحافظ على نسبة العرض/الارتفاع الأصلية (754×650) لئلا يتشوّه الشعار.
    scale = inner / max(CONTENT_W, CONTENT_H)
    new_w = max(1, round(CONTENT_W * scale))
    new_h = max(1, round(CONTENT_H * scale))

    art = src.resize((new_w, new_h), Image.LANCZOS).convert("RGBA")
    canvas.paste(art, ((size - new_w) // 2, (size - new_h) // 2), art)
    return canvas


def write_png(img: Image.Image, path: str) -> None:
    os.makedirs(os.path.dirname(path), exist_ok=True)
    img.save(path, "PNG", optimize=True)


def main() -> int:
    src = load_source()
    print("=== توليد أيقونات Android ===")
    print(f"  المصدر : {os.path.basename(SRC)}")
    print(f"  المحتوى: {CONTENT_W}×{CONTENT_H} بعد قطع الهوامش")
    print(f"  الخلفية: rgb{BACKGROUND}")
    print(f"  المنطقة الآمنة: {SAFE_RATIO:.2%} من الإطار (66/108)")
    print()

    made = 0
    for name, legacy, adaptive in DENSITIES:
        folder = os.path.join(RES, f"mipmap-{name}")

        # طبقة foreground التكيّفية: الرسم داخل المنطقة الآمنة، والخلفية شفافة.
        fg = adaptive_foreground(src, adaptive)
        write_png(fg, os.path.join(folder, "ic_launcher_foreground.png"))

        # الأيقونة المسطّحة للأجهزة القديمة: الشعار على خلفية صلبة.
        flat = Image.new("RGB", (legacy, legacy), BACKGROUND)
        art = round_icon(src, max(1, round(legacy * 0.76)))
        flat.paste(art, ((legacy - art.width) // 2, (legacy - art.height) // 2))
        write_png(flat, os.path.join(folder, "ic_launcher.png"))
        made += 2

        print(f"  mipmap-{name:8} legacy={legacy:3}  adaptive={adaptive:3}  "
              f"foreground={adaptive:3}  ✓")

    print()
    print(f"  أُنتج {made} ملف صورة.")
    print("  (ملفات XML للأيقونة التكيّفية تُكتب من الجلسة نفسها أدناه.)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
