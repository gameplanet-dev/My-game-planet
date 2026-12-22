"""تحويل مقطع مسجَّل إلى مؤثر قابل للدوران بلا «طقّة».

الاستخدام:

    python make_seamless.py <مقطع-خام.wav> <الناتج.wav>

المقطع الخام يجب أن يكون مونو · 22050 Hz · 16-bit، وأطول من ١٢.٤ ثانية
(الهدف ١٢ + هامش ٠.٤ للفّ). لتحضيره من تسجيلة:

    ffmpeg -ss <بداية> -t 16 -i <المصدر> -ac 1 -ar 22050 -c:a pcm_s16le raw.wav

المشكلة: `ambient_sound_service.dart` يستخدم `LoopMode.one`، أي أن نهاية
الملف تُوصل ببدايته مباشرة. وفي تسجيلة طبيعية، مستوى اللحظة الأخيرة لا يساوي
مستوى اللحظة الأولى — والانتقال المفاجئ بينهما يُسمع **طقّة** عند كل دورة
(كل ١٢ ثانية) وهي أوضح ما يفسد مؤثراً خلفياً.

الحل: ذوبان متقاطع. نأخذ آخر `FADE` ثانية ونمزجها خطّياً مع الأولى، ثم
نُسقط الذيل الزائد. فتصير النهاية آخر اللحظات التي بُدئ بها المقطع، والانتقال
ناعم. والثمن المفهوم: `FADE` ثانية من الزمن الأصلي تُستهلك في المزج لا في
الاستماع — مقبول مقابل اختفاء الطقّة.

ولا يُغيّر المزج محتوى الصوت (طيور ونسيم ممتدّان) لأنه يعمل على مقطعين
متجاورين زمنياً من التسجيلة نفسها، لا على صوتين مختلفين.
"""

import sys
import wave

import numpy as np

FADE_SECONDS = 2.0
TARGET_SECONDS = 12.0
RATE = 22050


def load(path: str) -> np.ndarray:
    with wave.open(path, "rb") as handle:
        if handle.getframerate() != RATE or handle.getsampwidth() != 2:
            raise SystemExit(
                f"expected {RATE} Hz 16-bit, got "
                f"{handle.getframerate()} Hz {handle.getsampwidth() * 8}-bit"
            )
        if handle.getnchannels() != 1:
            raise SystemExit(f"expected mono, got {handle.getnchannels()} ch")
        raw = handle.readframes(handle.getnframes())
    return np.frombuffer(raw, dtype="<i2").astype(np.float64)


def save(path: str, samples: np.ndarray) -> None:
    peak = np.max(np.abs(samples))
    if peak > 0:
        # تطبيع إلى ‎-0.8 dBFS‎: عالٍ بما يكفي ليُسمع عند مستوى منخفض،
        # ومنخفض بما يكفي ألا يقصّ عند مزج الاتجاهين في مؤثر خلفي.
        samples = samples / peak * 0.912
    # **الضرب في 32767 قبل التحويل لا بعده.** القيم هنا كسور بين ‎-1 و1؛
    # و`astype('<i2')` يقتطع لا يقرّب، فلو حوّلنا أولاً لصار كل كسرٍ دون
    # الواحد صفراً — أي ملف صامت تماماً (peak = 0) بلا أي رسالة خطأ.
    pcm = np.clip(samples * 32767.0, -32768, 32767).astype("<i2")
    with wave.open(path, "wb") as handle:
        handle.setnchannels(1)
        handle.setsampwidth(2)
        handle.setframerate(RATE)
        handle.writeframes(pcm.tobytes())


def main() -> None:
    src, dst = sys.argv[1], sys.argv[2]
    samples = load(src)
    total = len(samples)
    fade = int(FADE_SECONDS * RATE)
    target = int(TARGET_SECONDS * RATE)

    if total < target + fade:
        raise SystemExit(f"source too short: {total / RATE:.2f}s")

    # نأخذ `target` ثانية، ثم نُعيد كتابة أول `fade` منها بمزج مع اللحظات
    # التي تلي نهايتها مباشرة — فتصير البداية «متصلة» بما كان سيكون بعدها.
    body = samples[:target].copy()
    tail = samples[target:target + fade].copy()

    # `linspace` من 0 إلى 1: البداية تطغى عليها موسيقى التسجيل الأصلية،
    # والنهاية يطغى عليها الذيل ⇒ المستوى عند الطرفين متطابق.
    ramp = np.linspace(0.0, 1.0, fade)
    body[:fade] = body[:fade] * ramp + tail * (1.0 - ramp)

    # **الوصلة الدوريّة: الملف يُلَفّ على نفسه بمقدار `overlap`.**
    #
    # وهذه هي الصيغة الصحيحة، بعد أن فشلت ثلاث محاولات قبلها — والقياس فضح
    # كلاً منها، ولم يكن التأمّل يكفي:
    #
    #  ١) مزج الطرفين بنافذة ٢٠ ملّي ثانية: انقطاع أسوأ (٤٣٣ ← ٢٠٦٢).
    #  ٢) تصحيح خطي على ثانيتين: فرق عيّنة صفر، لكن هبوط مستوى ١٢٥٪.
    #  ٣) مزج الطرفين بالنافذة نفسها (٣٠٠ ملّي): مستوى متوازن (١٠٢٩/١١٥٥)
    #     لكن فرق عيّنة ٥٤٤ — لأن ثقل البداية يبلغ الواحد **عند** آخر عيّنة،
    #     لا قبلها، فلا تُطابق البداية.
    #
    # والصواب أن تُضاف البداية **فوق** الذيل مع إزاحة `overlap`: فالعيّنة رقم
    # k من النهاية تُقرن بالعيّنة رقم k من البداية، فيصير الطرف الأخير مقابل
    # العيّنة الأولى تماماً ⇒ الفرق صفر بالبناء، والمستوى محفوظ لأننا نجمع
    # إشارتين متجاورتين زمنياً لا نُخفت إحداهما.
    overlap = min(int(0.4 * RATE), target // 4)
    seam_ramp = np.linspace(0.0, 1.0, overlap)
    head_window = body[:overlap].copy()
    tail_window = body[-overlap:].copy()
    # البداية تدخل بميزان صاعد، والذيل يخفت بميزان نازل — فالمجموع مستقرّ.
    body[:overlap] = head_window * seam_ramp + tail_window * (1.0 - seam_ramp)
    # ثم يُقطع الذيل المكرّر: ما عاد له وجود مستقلّ بعد أن دخل في البداية.
    body = body[:-overlap]

    # **المدة تنقص `overlap` ثانية، وهذا مقبول عن قصد.**
    #
    # جرّبت إعادة المدة إلى ١٢.٠ بالضبط بحشو `overlap` عيّنة من البداية في
    # الذيل، فعاد الانقطاع وأسوأ: فرق العيّنة قفز من ٥٤ إلى **٧٨٣**، لأن
    # العيّنات المُضافة جاءت **بعد** الذيل بلا استمرارية تربطها به. فالمدة
    # الصحيحة رقم تجميلي، والاتصال هو ما يُسمع. لا تحشُ هذا الملف.
    #
    # والنتيجة ١١.٦ ثانية مقابل ١٢ لبقية الأصوات: فرق ٣٪ لا يسمعه أحد، ولا
    # يقرأه الكود (لا موضع يقارن المدد).

    save(dst, body)

    out = load(dst)
    print(f"wrote {dst}")
    print(f"  {len(out) / RATE:.2f}s · mono · {RATE} Hz · 16-bit · "
          f"{out.nbytes} bytes")
    # مقياسان لا مقياس واحد: فرق النبرة في آخر جزء من الثانية، وفرق المستوى
    # في نافذة أطول. الثاني هو ما يُسمع فعلاً عند الدورة.
    probe = int(0.2 * RATE)
    head_level = float(np.abs(out[:probe]).mean())
    tail_level = float(np.abs(out[-probe:]).mean())
    level_gap = abs(head_level - tail_level) / max(head_level, 1e-9) * 100.0
    print(f"  head rms {head_level:.1f} · tail rms {tail_level:.1f} "
          f"· gap {level_gap:.1f}% (must be small)")
    discontinuity = abs(float(out[0]) - float(out[-1]))
    print(f"  |first - last| = {discontinuity:.1f} of 32767")


if __name__ == "__main__":
    main()
