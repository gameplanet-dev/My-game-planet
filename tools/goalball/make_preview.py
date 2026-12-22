"""يبني ملفات استماع للمقارنة السريعة بين الجهات الثلاث.

الفكرة: ثلاث جهات × أربع مدد = اثنا عشر ملفاً، وسماعها واحداً واحداً مملّ
ولا يكشف الفرق. فنبني هنا ملفاً واحداً لكل جهة يجمع مدّاتها الأربع متتابعة
بفاصل صمت قصير — فيسمع المستخدم **الجهة** ويتجاهل المدة.

وسطر ثانٍ يقارن الجهات الثلاث جنباً إلى جنب بمدّة واحدة (1500) لأنه أطولها
فأوضحها.

الناتج مونو 22050 Hz لتسهيل السماع لا للتشغيل: ملفات التطبيق تبقى كما هي
(48000/ستيريو). هذا ملف مراجعة لا أصل.
"""
from __future__ import annotations

import wave
from pathlib import Path

import numpy as np

HERE = Path(__file__).resolve().parent
PROJECT = HERE.parent.parent
AUDIO = PROJECT / "assets" / "audio" / "games" / "goalball"
OUT = PROJECT / "tools" / "goalball" / "preview"

STAGES = (700, 1200, 1300, 1500)
DIRECTIONS = ("up", "down", "center")
DIRECTION_AR = {"up": "عالية", "down": "منخفضة", "center": "وسط"}
OUT_SR = 22050
GAP_S = 0.45          # فاصل صمت بين المقاطع
LEAD_S = 0.10


def read_stereo(path: Path) -> np.ndarray:
    """يقرأ wav ستيريو 16-bit ويرجعه أحادي float في [-1, 1]."""
    with wave.open(str(path), "rb") as w:
        assert w.getsampwidth() == 2, f"{path.name}: ليس 16-bit"
        ch = w.getnchannels()
        sr = w.getframerate()
        raw = w.readframes(w.getnframes())
    data = np.frombuffer(raw, dtype="<i2").astype(np.float64) / 32768.0
    if ch == 2:
        data = data.reshape(-1, 2).mean(axis=1)
    return data


def resample(x: np.ndarray, src_sr: int, dst_sr: int) -> np.ndarray:
    """إعادة تشكيل بسيطة بالاستيفاء الخطي — كافية لملف مراجعة."""
    if src_sr == dst_sr:
        return x
    n = int(round(len(x) * dst_sr / src_sr))
    src_idx = np.linspace(0, len(x) - 1, n)
    return np.interp(src_idx, np.arange(len(x)), x)


def write_mono(path: Path, x: np.ndarray) -> None:
    x = np.clip(x, -1.0, 1.0)
    pcm = np.clip(x * 32767.0, -32768, 32767).astype("<i2")
    path.parent.mkdir(parents=True, exist_ok=True)
    with wave.open(str(path), "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(OUT_SR)
        w.writeframes(pcm.tobytes())


def silence(seconds: float) -> np.ndarray:
    return np.zeros(int(round(seconds * OUT_SR)))


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    made: list[tuple[str, float]] = []

    # (١) ملف لكل جهة: مدّاتها الأربع متتابعة، الأقصر أولاً
    for direction in DIRECTIONS:
        chunks = [silence(LEAD_S)]
        for stage in STAGES:
            src = AUDIO / f"goalball_throw_{direction}_{stage}_stereo.wav"
            if not src.exists():
                raise SystemExit(f"ملف مفقود: {src.name}")
            with wave.open(str(src), "rb") as w:
                src_sr = w.getframerate()
            x = resample(read_stereo(src), src_sr, OUT_SR)
            chunks.append(x)
            chunks.append(silence(GAP_S))
        joined = np.concatenate(chunks)
        name = f"preview_{direction}_all-durations.wav"
        write_mono(OUT / name, joined)
        made.append((name, len(joined) / OUT_SR))

    # (٢) ملف مقارنة: الجهات الثلاث بمدّة 1500 وحدها
    chunks = [silence(LEAD_S)]
    for direction in DIRECTIONS:
        src = AUDIO / f"goalball_throw_{direction}_1500_stereo.wav"
        with wave.open(str(src), "rb") as w:
            src_sr = w.getframerate()
        chunks.append(resample(read_stereo(src), src_sr, OUT_SR))
        chunks.append(silence(GAP_S))
    joined = np.concatenate(chunks)
    name = "preview_three-directions_1500.wav"
    write_mono(OUT / name, joined)
    made.append((name, len(joined) / OUT_SR))

    print("ملفات المراجعة:")
    for name, secs in made:
        print(f"  {name:44s} {secs:5.2f}s")
    print(f"\nالمجلد: {OUT}")
    print("ترتيب المدّات داخل ملف كل جهة: " + " · ".join(f"{s}" for s in STAGES))


if __name__ == "__main__":
    main()
