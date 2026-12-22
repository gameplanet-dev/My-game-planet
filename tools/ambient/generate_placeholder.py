"""توليد مؤثر «قرية هادئة في النهار مع تغريد الطيور».

الغرض: **ملف عامل مؤقت** بنفس مواصفات أصوات المشروع الحالية بالضبط
(مونو · ‎22050 Hz‎ · ‎16-bit PCM‎ · ١٢ ثانية) كي تعمل الميزة فوراً وتُستبدل
التسجيلة الحقيقية لاحقاً بمجرد نسخ ملف فوقه — بلا أي تعديل في الكود.

ولماذا لم أكتفِ بملف صامت: الصمت يمرّ في كل الاختبارات ثم يبدو «العطل»
أن الصوت لا يُسمع. ملف مسموع يكشف فوراً إن كان الربط صحيحاً.
"""

import sys
import wave

import numpy as np

SECONDS = 12
RATE = 22050
OUT = sys.argv[1] if len(sys.argv) > 1 else "assets/audio/ambient/day_village_birds.wav"

rng = np.random.default_rng(20260917)
n = SECONDS * RATE
t = np.arange(n, dtype=np.float64) / RATE

# --- طبقة ١: نسيم ناعم (ضجيج مُرشَّح — الترشيح يجعل النسيج متناسقاً ممتداً) ---
white = rng.standard_normal(n)
smooth = np.convolve(white, np.ones(600) / 600, mode="same")
smooth /= (np.max(np.abs(smooth)) or 1.0)
breeze = 0.18 * smooth

# --- طبقة ٢: حفيف أوراق عالٍ خفيف ---
leaves = np.convolve(rng.standard_normal(n), np.ones(60) / 60, mode="same")
leaves /= (np.max(np.abs(leaves)) or 1.0)
foliage = 0.05 * leaves

# --- طبقة ٣: تغريد طيور متفرّق ---
# كل تغريدة: منحنى جيبي ذو رجفة ترددية (حيث تعطي «الزقزقة» لمسة غير مستقرة
# توحي بكائن حي لا بنغمة مصنوعة) مع فتح/إغلاق تدريجي من الطرفين.
birds = np.zeros(n)
for _ in range(46):
    start = rng.integers(0, n - RATE)
    length = int(rng.uniform(0.05, 0.22) * RATE)
    bl = np.arange(length) / RATE
    base = rng.uniform(1800, 3600)
    vibrato = 1.0 + 0.22 * np.sin(2 * np.pi * rng.uniform(12, 26) * bl)
    chirp = np.sin(2 * np.pi * base * vibrato * bl)
    # تراكب أوتار عليا بسيطة لسمة «صفيرية»
    chirp += 0.35 * np.sin(2 * np.pi * base * 2.02 * vibrato * bl)
    envelope = np.sin(np.pi * np.arange(length) / length) ** 2
    amplitude = rng.uniform(0.05, 0.14)
    birds[start:start + length] += amplitude * chirp * envelope

# --- دمج وقصر ---
# `clip` قبل `tanh` يمنع القمم الحادة من أن تصير تشويهاً مسموعاً.
signal = breeze + foliage + birds
signal = np.tanh(signal * 1.15) * 0.85

# --- إطباق الحلقات: المقطع الأخير يذوب في المقطع الأول ---
# بدونه تُسمع «طقّة» عند كل دورة (‎LoopMode.one‎). والذوبان المتقاطع لا يحلّ
# المشكلة تماماً في مقطع قصير، لكنه يجعلها غير ملحوظة تحت النسيم.
cross = int(0.5 * RATE)
head = signal[:cross].copy()
tail = signal[-cross:].copy()
ramp = np.linspace(0.0, 1.0, cross)
signal[:cross] = head * ramp + tail * (1.0 - ramp)

# --- تطبيع وتكميم ---
peak = np.max(np.abs(signal)) or 1.0
signal = signal / peak * 0.92
pcm = np.clip(signal * 32767.0, -32768, 32767).astype("<i2")

with wave.open(OUT, "wb") as handle:
    handle.setnchannels(1)
    handle.setsampwidth(2)
    handle.setframerate(RATE)
    handle.writeframes(pcm.tobytes())

print(f"wrote {OUT}")
print(f"  mono · {RATE} Hz · 16-bit · {SECONDS}s · {pcm.nbytes} bytes")
print(f"  peak {int(np.max(np.abs(pcm)))}/32767 · rms {int(np.sqrt(np.mean(pcm.astype(float) ** 2)))}")
