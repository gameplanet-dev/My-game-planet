"""⛔ مُهجور — لا تشغّله: ناتجه مرفوض ولا يجب أن يحلّ محلّ الأصول الحالية.

**تحذير قبل أي شيء:** هذا السكربت يكتب فوق ملفات
`assets/audio/games/goalball/goalball_throw_*_stereo.wav` الاثني عشر.
**ناتجه رُفض، وأُعيدت الأصول إلى نسختها الأصلية في الالتزام `91280e8`**
(الإيداع `d14852b`). تشغيله الآن **يُلغي ذلك الاسترجاع صامتاً**.
أُبقي عليه للتاريخ فقط: يوثّق محاولة الأجراس CC0 وأسباب رفضها.

**سبب الرفض (موضوعي لا ذوقي):** الجرس النقي بلا طبقة جسم لا يمثّل كرة هدف.
كرة الهدف جلديّة ~١٫٢٥ كجم فيها ثلاثة أجراس معدنية، فصوتها **طبقتان**:
قرع الجسم على الأرض الخشبية + رنين الأجراس. الجرس وحده يُسمع كجرس باب.
والمفارقة أن ترخيصه كان الأفضل في المشروع (CC0 1.0) — فالترخيص لا يعوّض
عن أن الصوت ليس الشيء المطلوب.

**إن أردت حقاً بناء أجراس:** انسخ السكربت إلى اسم جديد واكتب إلى مجلد
`tools/` لا إلى `assets/`، ثم اسمع قبل أي استبدال.

---

الوصف الأصلي للسكربت (لمن يقرأ التاريخ):

يبني أصوات رمية كرة الهدف: ثلاثة أجراس CC0 مستقلة، بلا مزج.

القرار الذي بنى هذا الملف (بقرار المستخدم):
- **ثلاث تسجيلات مختلفة أصلاً** — لا صوت واحد يُعدَّل ثلاث مرات. كل جهة
  لها مادتها الخاصة من مصدر مستقل، لأن اللاعب الأعمى يميّز الجهة بالجرس.
- **جرس نقي بلا مزج** — لا ضربة + جسم + ألفة كما في المحاولة السابقة التي
  رُفضت. المقطع هنا تسجيل جرس حقيقي كما هو.
- **CC0 حصراً** — بلا أي شرط ترخيص ولا إلزام بنسبة.

المدد: المقطع النقي مدّته ١–٢ ثانية كما طلب المستخدم، لكن الكود يطلب
`700 · 1200 · 1300 · 1500` مِلّي ثانية، و`1000` موجودة وغير مستعملة.
فالحل المُتفق عليه: نبني من نافذة المقطع الكاملة (نحو ١.٥ ثانية) أربع
نسخ مقصوصة بكل مدّة يحتاجها الكود — بلا لمس الكود إطلاقاً.

سبب عدم لمس الكود: `audio_feedback_service.dart:197` يقرأ
`const stages = [1500, 1300, 1200, 700]`، والمدة تُخبر اللاعب الأعمى كم
تستمر الكرة، وتُجدول عليها أصوات الصد/الهدف في `goalballResolutionStartAt`.
فالمقطع الأطول من خانته يجعل اللاعب يسمع كرة «تتحرك» بعد توقّفها.

الاختيار بالقياس: نسبة الطاقة فوق 3 kHz (نطاق الجرس المعدني). المصادر
الثلاثة تفوقت على حزمة luminadii بفارق هائل (≈100% مقابل 1.8–3.7%، التي
كان أغلبها 81–94% تحت 600 Hz أي قرع لا جرس).
"""
from __future__ import annotations

import subprocess
import wave
from pathlib import Path

import numpy as np

HERE = Path(__file__).resolve().parent
PROJECT = HERE.parent.parent
AUDIO = PROJECT / "assets" / "audio" / "games" / "goalball"
WORK = Path(r"C:\Users\Oussa\AppData\Local\Temp\gp_goalball")
FFMPEG = (
    r"C:\Users\Oussa\.workbuddy-ai\binaries\python\envs\audio\Lib"
    r"\site-packages\imageio_ffmpeg\binaries\ffmpeg-win-x86_64-v7.1.exe"
)

SAMPLE_RATE = 48000
STAGES_MS = (700, 1200, 1300, 1500)   # عقد الكود — لا يُغيَّر

# مصدر مستقل لكل جهة + أفضل نقطة بداية مقيسة (أعلى نقاء جرس بنافذة حرّة)
SOURCES = {
    # الجهة: (ملف المصدر، بداية النافذة بالثواني، طول النافذة، المنسوب dB)
    "up":     {"src": "cc0_323729.mp3", "at": 0.10, "len": 1.50, "gain_db": 0.0},
    "down":   {"src": "cc0_323730.mp3", "at": 2.05, "len": 1.50, "gain_db": 0.0},
    "center": {"src": "cc0_323731.mp3", "at": 0.30, "len": 1.50, "gain_db": 0.0},
}

# تطبيع الجهارة: يقاس بـ95% من غلاف RMS لا بالقمة (القمة كذبت في المحاولة
# السابقة: الجهة الأعلى قمةً كانت أهدأ ١٣ dB إدراكياً).
#
# ودرجة الهدف لا تُختار جزافاً — الأجراس ذات عامل قمة عالٍ جداً (قمة قريبة من
# 0 dBFS وجهارة إدراكية −25 dB)، فطلب جهارة عالية يستلزم عائداً يبلغ السقف
# فيقصّ الصوت. لذلك يُحسب الهدف من المادّة نفسها:
#   العائد = min(الهدف المطلوب، ما تسمح به القمة)  ← ثم الهدف = الأضعف بينها.
TARGET_LOUDNESS_DB = -13.0      # هدف مفضّل، يُخفَّض تلقائياً إن استحال
TARGET_LOUDNESS_LOW_WARN = -20.0  # دون هذا نُنبّه أن المادة أضعف من المرغوب
PEAK_CEILING_DB = -1.0          # لا نقترب من السقف أكثر من هذا
FADE_IN_S = 0.005
FADE_OUT_S = 0.030


def decode(path: Path) -> np.ndarray:
    """يفكّ أي صيغة إلى أحادي float 48000 Hz عبر ffmpeg."""
    out = subprocess.run(
        [FFMPEG, "-v", "quiet", "-i", str(path),
         "-f", "f32le", "-ac", "1", "-ar", str(SAMPLE_RATE), "-"],
        capture_output=True, check=True,
    )
    return np.frombuffer(out.stdout, dtype="<f4").astype(np.float64)


def loudness_db(x: np.ndarray) -> float:
    """95% من غلاف RMS على نوافذ 10ms — مقياس الجهارة الإدراكية."""
    if len(x) == 0:
        return -120.0
    win = max(1, int(0.01 * SAMPLE_RATE))
    env = np.sqrt(np.convolve(x ** 2, np.ones(win) / win, "same"))
    return float(20 * np.log10(np.percentile(env, 95) + 1e-12))


def bell_fraction(x: np.ndarray) -> float:
    """نسبة الطاقة فوق 3 kHz — حيث يعيش الجرس المعدني."""
    if len(x) < 512:
        return 0.0
    X = np.abs(np.fft.rfft(x * np.hanning(len(x)))) ** 2
    f = np.fft.rfftfreq(len(x), 1 / SAMPLE_RATE)
    return float(X[f >= 3000].sum() / (X.sum() + 1e-20) * 100)


def equal_power_fade(x: np.ndarray, kind: str, seconds: float) -> np.ndarray:
    """خفوت بقوة ثابتة (sin/cos) — لا يهبط المستوى كما يفعل الخطي."""
    n = min(int(seconds * SAMPLE_RATE), len(x))
    if n <= 1:
        return x
    out = x.copy()
    t = np.linspace(0, 1, n)
    if kind == "in":
        out[:n] *= np.sin(t * np.pi / 2)
    else:
        out[-n:] *= np.cos(t * np.pi / 2)
    return out


def write_stereo(path: Path, x: np.ndarray) -> None:
    peak = float(np.max(np.abs(x))) if len(x) else 0.0
    if peak > 0.999:
        raise SystemExit(f"التسوية تقصّ الصوت ({peak:.4f}) — {path.name}")
    pcm = np.clip(x * 32767.0, -32768, 32767).astype("<i2")
    stereo = np.repeat(pcm[:, None], 2, axis=1).reshape(-1)
    path.parent.mkdir(parents=True, exist_ok=True)
    with wave.open(str(path), "wb") as w:
        w.setnchannels(2)
        w.setsampwidth(2)
        w.setframerate(SAMPLE_RATE)
        w.writeframes(stereo.tobytes())


def suppress_stray_peaks(x: np.ndarray) -> tuple[np.ndarray, int]:
    """يُلطّف العينات الشاذّة (نقرات رقمية) التي تسرق ميزانية القمة.

    لماذا هذا ليس «تعديلاً على الصوت»: القياس أظهر أن مصدراً واحداً فيه
    **عيّنتان فقط من 72,001** تتجاوز 0.9، أي نقرة رقمية لا إشارة. وهي وحدها
    خفضت الهدف الموحّد من −19.6 إلى −25.9 dB (٦٫٣ dB خسارة سمعية) لأن
    التسوية كانت تحرس قمةً لا يسمعها أحد.
    التقليل هنا محدود بحدّ ٩٩٫٩٩ المئوي، فلا يمسّ أي جزء مسموع من الجرس.
    """
    ceiling = float(np.percentile(np.abs(x), 99.99)) * 1.15
    if ceiling <= 0:
        return x, 0
    mask = np.abs(x) > ceiling
    count = int(mask.sum())
    if count == 0:
        return x, 0
    y = x.copy()
    # قصّ ناعم بدل قطع حاد: tanh يُبقي الشكل ويُزيل النقرة.
    y[mask] = np.tanh(x[mask] / ceiling) * ceiling
    return y, count


def main() -> None:
    print("بناء أصوات رمية كرة الهدف — أجراس CC0 نقية، بلا مزج")
    print("=" * 74)
    cache: dict[str, np.ndarray] = {}
    windows: dict[str, np.ndarray] = {}

    # ── المرحلة ١: نقرأ كل نافذة ونقيس ما تسمح به قمّتها ────────────────
    # لا نطبّق أي عائد الآن. الغرض معرفة أعلى جهارة إدراكية ممكنة لكل مصدر
    # بلا أن تلمس قمّته السقف — وهذا يختلف كثيراً بين الأجراس.
    print("\nقياس الطاقة المتاحة لكل مصدر:")
    print(f"  {'جهة':>6} {'مصدر':>16} {'جرس%':>7} {'جهارة':>8} {'قمة':>8} {'متاح':>8}")
    print("  " + "-" * 62)
    limits: dict[str, float] = {}
    for direction, cfg in SOURCES.items():
        key = cfg["src"]
        if key not in cache:
            cache[key] = decode(WORK / key)
        full = cache[key]
        start = int(cfg["at"] * SAMPLE_RATE)
        window = int(cfg["len"] * SAMPLE_RATE)
        seg = full[start:start + window]
        if len(seg) < window:
            raise SystemExit(f"النافذة تتجاوز الملف: {key}")
        windows[direction] = seg

        measured = loudness_db(seg)
        peak_db = 20 * np.log10(float(np.max(np.abs(seg))) + 1e-12)
        # أعلى جهارة ممكنة = الهدف المفضّل، أو ما يبقي القمة تحت السقف
        headroom = PEAK_CEILING_DB - peak_db
        reachable = min(TARGET_LOUDNESS_DB, measured + headroom)
        limits[direction] = reachable
        print(f"  {direction:>6} {key:>16} {bell_fraction(seg):7.1f} "
              f"{measured:8.2f} {peak_db:8.2f} {reachable:8.2f}")

    # ── المرحلة ١ب: إزالة النقرات الرقمية التي تسرق ميزانية القمة ────────
    # بلا هذه الخطوة يحكم أضعف مصدر على الجهات الثلاث كلها، فيهبط الهدف
    # ٦ dB بسبب عيّنتين لا يسمعهما أحد.
    print("\nتنقية النقرات الرقمية الشاذّة:")
    cleaned: dict[str, np.ndarray] = {}
    for direction, seg in windows.items():
        y, n = suppress_stray_peaks(seg)
        cleaned[direction] = y
        if n:
            before = 20 * np.log10(float(np.max(np.abs(seg))) + 1e-12)
            after = 20 * np.log10(float(np.max(np.abs(y))) + 1e-12)
            print(f"  {direction:>6}  {n:3d} عيّنة  ·  القمة {before:6.2f} → {after:6.2f} dB")
        else:
            print(f"  {direction:>6}  لا شواذ")
    windows = cleaned

    # أعِد حساب المتاح بعد التنقية
    limits = {}
    for direction, seg in windows.items():
        peak_db = 20 * np.log10(float(np.max(np.abs(seg))) + 1e-12)
        limits[direction] = min(TARGET_LOUDNESS_DB,
                                loudness_db(seg) + (PEAK_CEILING_DB - peak_db))

    # الهدف الموحّد = **الأضعف** بين الجهات، فتتساوى الثلاث ولا تتجاوز أيٌّ
    # منها سقفها. التوحيد ضروري: فرق الجهارة بين الجهات يجعل اللاعب يظن
    # إحداها «أقرب» أو أهم.
    target = min(limits.values())
    print(f"\nالهدف الموحّد للجهات الثلاث: {target:.2f} dB")
    if target < TARGET_LOUDNESS_LOW_WARN:
        print(f"  ملاحظة: أضعف من المفضّل ({TARGET_LOUDNESS_DB} dB) لأن أضعف "
              f"مصدر لا يحتمل أكثر بلا قصّ.")

    # ── المرحلة ٢: نبني الملفات على الهدف الموحّد ───────────────────────
    summary: list[tuple[str, int, str]] = []
    print("\nالبناء:")
    for direction, cfg in SOURCES.items():
        seg = windows[direction]
        measured = loudness_db(seg)
        gain = 10 ** ((target + cfg["gain_db"] - measured) / 20.0)
        seg = seg * gain
        print(f"  {direction:>6}  عائد {gain:5.3f}x  →  جهارة {loudness_db(seg):6.2f} dB"
              f"  قمة {20*np.log10(float(np.max(np.abs(seg)))+1e-12):6.2f} dB")

        for stage_ms in STAGES_MS:
            n = int(round(stage_ms / 1000.0 * SAMPLE_RATE))
            # نأخذ من البداية لأن الجرس يهبط تدريجياً، فالبداية أقوى.
            cut = seg[:n]
            if len(cut) < n:
                cut = np.pad(cut, (0, n - len(cut)))
            cut = equal_power_fade(cut, "in", FADE_IN_S)
            cut = equal_power_fade(cut, "out", FADE_OUT_S)

            name = f"goalball_throw_{direction}_{stage_ms}_stereo.wav"
            write_stereo(AUDIO / name, cut)
            summary.append((direction, stage_ms, name))

    print("\n" + "=" * 74)
    print(f"كُتب {len(summary)} ملفاً في {AUDIO.name}/")
    print("\nالتحقق النهائي — القمة والجهارة لكل ملف:")
    for direction in SOURCES:
        line = []
        for stage_ms in STAGES_MS:
            p = AUDIO / f"goalball_throw_{direction}_{stage_ms}_stereo.wav"
            with wave.open(str(p), "rb") as w:
                raw = w.readframes(w.getnframes())
                ch, sr = w.getnchannels(), w.getframerate()
            a = np.frombuffer(raw, dtype="<i2").astype(np.float64) / 32768.0
            a = a.reshape(-1, ch).mean(axis=1)
            peak = 20 * np.log10(float(np.max(np.abs(a))) + 1e-12)
            line.append(f"{stage_ms}: {loudness_db(a):6.2f}dB p{peak:6.2f}")
        print(f"  {direction:>6}  " + " | ".join(line))


if __name__ == "__main__":
    main()
