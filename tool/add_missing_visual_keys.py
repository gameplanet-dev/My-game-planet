"""إكمال مفاتيح الترجمة الناقصة (4 نصوص) في اللغات الثلاث.

المفاتيح موجودة في الكود لكنها غائبة عن قواميس english/french/spanish،
وهو ما يخالف قاعدة المشروع: كل نص عربي معروض للمستخدم له مفتاح في اللغات
الثلاث. تُضاف إلى آخر خريطة (CoverageFixes) اتساقاً مع النمط المتبع.
"""
import io
import os

ROOT = r"C:\Users\Oussa\StudioProjects\GamePlanet_source_with_out_ads"

ENTRIES = {
    "english": {
        "جارٍ الانضمام إلى الغرفة... انتظر لحظة.":
            "Joining the room... please wait.",
        "تعذر الانضمام إلى الغرفة. حاول مرة أخرى.":
            "Unable to join the room. Please try again.",
        "تم فتح الباب ودخول الغرفة.":
            "The door was opened and you entered the room.",
        "جارٍ التحقق من بيانات الغرفة...":
            "Checking room details...",
    },
    "french": {
        "جارٍ الانضمام إلى الغرفة... انتظر لحظة.":
            "Connexion à la salle... veuillez patienter.",
        "تعذر الانضمام إلى الغرفة. حاول مرة أخرى.":
            "Impossible de rejoindre la salle. Veuillez réessayer.",
        "تم فتح الباب ودخول الغرفة.":
            "La porte a été ouverte et vous êtes entré dans la salle.",
        "جارٍ التحقق من بيانات الغرفة...":
            "Vérification des informations de la salle...",
    },
    "spanish": {
        "جارٍ الانضمام إلى الغرفة... انتظر لحظة.":
            "Uniéndose a la sala... espera un momento.",
        "تعذر الانضمام إلى الغرفة. حاول مرة أخرى.":
            "No se pudo unir a la sala. Inténtalo de nuevo.",
        "تم فتح الباب ودخول الغرفة.":
            "Se abrió la puerta y entraste en la sala.",
        "جارٍ التحقق من بيانات الغرفة...":
            "Verificando los datos de la sala...",
    },
}


def main() -> None:
    for lang, pairs in ENTRIES.items():
        path = os.path.join(
            ROOT, "lib", "src", "core", "l10n", "strings", f"{lang}.dart"
        )
        with io.open(path, "r", encoding="utf-8") as fh:
            text = fh.read()
        anchor = f"const {lang}CoverageFixes = {{\n"
        if anchor not in text:
            raise SystemExit(f"anchor not found in {lang}")
        block = ""
        for key, value in pairs.items():
            if f"'{key}'" in text:
                print(f"skip (exists) {lang}: {key[:30]}")
                continue
            block += f"  '{key}':\n      '{value}',\n"
        if not block:
            continue
        text = text.replace(anchor, anchor + block, 1)
        with io.open(path, "w", encoding="utf-8") as fh:
            fh.write(text)
        print(f"updated {lang}: +{block.count(chr(39) + ':')} entries")


if __name__ == "__main__":
    main()
    print("done")
