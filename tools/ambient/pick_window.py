"""اختيار المقطع الأفضل من تسجيلة طويلة بقياس لا بذوق.

المشكلة التي يحلّها: التسجيلة ٦٠ دقيقة؛ وأخذ أول ١٢ ثانية عشوائياً قد يقع
على فراغ بين تغريدتين فيبدو الناتج «نسيماً» لا «قرية بطيور». والبشر يختارون
بالسماع، ومن يشغّل الأداة قد لا يسمع — فالأداة تقيس.

المقياس: تغريد الطيور يترك طاقة في النطاق **٢–٨ kHz** لا يتركها النسيم ولا
حفيف الأوراق (وكلاهما طاقة تحت ٢ kHz). فالنافذة ذات النسبة الأعلى بين
(٢–٨ kHz) و(المجموع) هي الأغنى بالطيور وليست الأعلى صوتاً بالضرورة —
وهذا فرق مهم: نريد الأغنى بالطيور لا الأعلى صوتاً.

الاستخدام:

    python pick_window.py <ملف-المصدر> [أقصى-ثواني-للفحص]

ويحتاج `ffmpeg` متاحاً. على Windows: إما أن يكون في PATH، أو مرّر مساره في
متغيّر البيئة `FFMPEG`. وللحصول عليه بلا تثبيت نظامي:

    pip install imageio-ffmpeg
    # ثم مساره من: python -c "import imageio_ffmpeg;print(imageio_ffmpeg.get_ffmpeg_exe())"
"""

import json
import os
import shutil
import subprocess
import sys

WINDOW = 12.0      # طول المقطع المطلوب (مطابق لبقية أصوات المشروع)
STEP = 4.0         # خطوة الفحص


def ffmpeg_path() -> str:
    """يجد ffmpeg من البيئة أو من PATH، وإلا يتوقف برسالة مفهومة."""
    override = os.environ.get("FFMPEG")
    if override:
        if not os.path.exists(override):
            raise SystemExit(f"FFMPEG points to a missing file: {override}")
        return override
    found = shutil.which("ffmpeg")
    if found:
        return found
    try:                                    # حزمة تُنزّل ffmpeg بلا تثبيت نظامي
        import imageio_ffmpeg
        return imageio_ffmpeg.get_ffmpeg_exe()
    except Exception:
        raise SystemExit(
            "ffmpeg was not found. Put it on PATH, or set the FFMPEG "
            "environment variable, or: pip install imageio-ffmpeg"
        )

WINDOW = 12.0      # طول المقطع المطلوب (مطابق لبقية أصوات المشروع)
STEP = 4.0         # خطوة الفحص


def bird_energy(ffmpeg: str, source: str, start: float) -> tuple[float, float, float]:
    """يرجع (طاقة الحزمة العليا، الطاقة الكلية، نسبتُهما) لمقطع عند start."""
    # `highpass` + `lowpass` يعزلان نطاق الطيور، ثم `volumedetect` يقيس مستواه.
    out = subprocess.run(
        [ffmpeg, "-hide_banner", "-ss", str(start), "-t", str(WINDOW),
         "-i", source, "-af", "highpass=f=2000,lowpass=f=8000,volumedetect",
         "-f", "null", "-"],
        capture_output=True, text=True, errors="replace",
    ).stderr
    bird = _mean_volume(out)

    out_all = subprocess.run(
        [ffmpeg, "-hide_banner", "-ss", str(start), "-t", str(WINDOW),
         "-i", source, "-af", "volumedetect", "-f", "null", "-"],
        capture_output=True, text=True, errors="replace",
    ).stderr
    total = _mean_volume(out_all)
    return bird, total, bird - total


def _mean_volume(text: str) -> float:
    for line in text.splitlines():
        if "mean_volume:" in line:
            return float(line.split("mean_volume:")[1].split("dB")[0].strip())
    return -99.0


def main() -> None:
    if len(sys.argv) < 2:
        raise SystemExit("usage: pick_window.py <source> [max-seconds]")
    source = sys.argv[1]
    if not os.path.exists(source):
        raise SystemExit(f"source not found: {source}")
    ffmpeg = ffmpeg_path()
    duration = float(sys.argv[2]) if len(sys.argv) > 2 else 480.0

    results = []
    t = 0.0
    while t + WINDOW <= duration:
        bird, total, ratio = bird_energy(ffmpeg, source, t)
        results.append({"start": t, "bird": round(bird, 2),
                        "total": round(total, 2), "ratio": round(ratio, 2)})
        t += STEP

    if not results:
        raise SystemExit(f"source shorter than one {WINDOW}s window")

    results.sort(key=lambda r: r["ratio"], reverse=True)
    print(f"scanned {len(results)} windows of {WINDOW}s\n")
    print("TOP 8 by bird-presence ratio (higher = more birdsong):")
    for r in results[:8]:
        print(f"  t={r['start']:6.1f}s  bird={r['bird']:7.2f}  "
              f"total={r['total']:7.2f}  ratio={r['ratio']:6.2f}")

    best = results[0]
    print(f"\nchosen start: {best['start']}s")
    print("next step (needs ~2s more than the target for the loop wrap):")
    print(f'  ffmpeg -ss {best["start"]} -t 16 -i "{source}" '
          f"-ac 1 -ar 22050 -c:a pcm_s16le raw.wav")
    print("  python make_seamless.py raw.wav day_village_birds.wav")
    print(json.dumps(best))


if __name__ == "__main__":
    main()
