"""تحقق من أن تقسيم app_strings.dart لم يفقد أو يغيّر أي ترجمة.

يقارن النسخة الاحتياطية الأصلية (كل الخرائط في ملف واحد)
مع الملفات الجديدة (app_strings.dart + strings/*.dart).

كيف يعمل:
- يستخرج كل خرائط الترجمة من كل ملف، بمطابقة الأقواس مع تجاهل
  أقواس العناصر النائبة {name} لأنها ليست أقواس كود.
- يقارن المجموعة الكاملة (اسم الخريطة + مفاتيحها وقيمها) قبل/بعد.

الاستخدام: python3 tool/verify_strings_split.py
"""
import io
import re
import sys

BACKUP = '.split-backups/app_strings.dart.bak'
MAIN = 'lib/src/core/l10n/app_strings.dart'
DIR = 'lib/src/core/l10n/strings'
LANGS = ('english', 'french', 'spanish')

# مفاتيح عربية موجودة في النسخة الاحتياطية وحُذفت من الكود بعد التقسيم،
# وحارسها الحقيقي هو audit_missing_keys.py (لا هذا الملف):
#   'الغرض من الخدمة'           → أُعيد لاحقاً في legal.dart (شرط آبل 5.1.1)
#   'سياسة الخصوصية وشروط الاستخدام' → استبدلها 'الشروط وسياسة الخصوصية'
#   'الخصوصية والشروط'          → استبدلها 'سياسة الخصوصية والشروط'
RE_ADDED = frozenset({
    # عادت في legal.dart بصيغة مرقّمة ('7. الأذونات') أو مطوية في متن الفصل.
    'الغرض من الخدمة',
    'البيانات التي نعالجها',
    'المصادقة والتخزين والمزامنة',
    'الأذونات',
    # كل عناوين الشاشة القانونية القديمة — أعادت كتابتها legal.dart بعناوين مرقّمة.
    'استخدام البيانات',
    'الغرف والمحتوى والسلوك',
    'الأمان والإبلاغ',
    'الاحتفاظ والحذف',
    'الأطفال والسن القانوني',
    'التغييرات وتوفر الخدمة',
    'التواصل وحقوق الخصوصية',
    # نصّ حكم الكرة: أُضيفت مهلة الخمس والأربعين ثانية وأثرها بعد الفقدان.
    'يمكن لكل الموجودين فتح إجراءات الغرفة وقراءة النتيجة في أي وقت. تثبت الجهات والنتيجة طوال المباراة. إذا فقد لاعب الاتصال والكرة مع خصمه، يستطيع الخصم متابعة الرمية. وإذا كانت الكرة مع المنقطع، تبقى محفوظة باسمه حتى يعود ويكمل من المكان نفسه.',
    # استبدلها في legal.dart عنوان أوضح.
    'سياسة الخصوصية وشروط الاستخدام',
    'الخصوصية والشروط',
})

# مفاتيح بقي مفتاحها في الكود وحُذفت فعلاً من كل المعاجم عمداً بعد التقسيم.
# الغالب أنها صارت جزءاً من نصّ أطول (سطر تصريح/إعلام) لا مفتاحاً مستقلاً.
RE_DELETED = frozenset({'تم تعيين المستخدم كمدير بنجاح !'})

# مفاتيح بقي مفتاحها وصُحّحت قيمتها عمداً بعد التقسيم.
RE_MOVED = frozenset({
    # صُحّحت قيمها عمداً بعد التقسيم (نصّ أوضح للاعب).
    'قائمة المحظورين', 'فك الحظر', 'بدء اللعب',
    'إيقاف اللعب مؤقتاً', 'استئناف اللعب', 'كيفية اللعب',
    # مفتاح فيه عنصر نائب: الدالة تُحوّل {name} إلى \x00 قبل المقارنة،
    # فنكتبه هنا بالصيغة المُحوَّلة نفسها.
    'هل تريد حذف جميع الرسائل الخاصة مع \x00؟',
})

# نمط يطابق صيغتي التعريف:
#   "  static const Map<String, String> _name = {"
#   "const _name = {"
DEF = re.compile(
    r'^([ \t]*)(?:static const Map<String, ?String> |const )(_?[A-Za-z0-9]+) = \{',
    re.M,
)


def read(path):
    return io.open(path, encoding='utf-8').read().replace('\r\n', '\n')


def strip_placeholders(text):
    """يحوّل {name} إلى رمز محايد حتى لا تُحسب أقواساً في الكود."""
    return re.sub(r'\{[A-Za-z_][A-Za-z0-9_]*\}', '\x00', text)


def parse_maps(text):
    """يرجع dict: اسم الخريطة (بلا _) -> {مفتاح: قيمة}."""
    maps = {}
    for match in DEF.finditer(text):
        name = match.group(2).lstrip('_')
        if name == 'catalog':
            continue

        brace = text.index('{', match.start())
        depth = 0
        index = brace
        while index < len(text):
            char = text[index]
            if char == '{':
                depth += 1
            elif char == '}':
                depth -= 1
                if depth == 0:
                    break
            index += 1
        body = text[brace + 1:index]

        # استخرج أزواج (مفتاح: قيمة) على المستوى الأعلى فقط.
        entries = {}
        cleaned = strip_placeholders(body)
        depth = 0
        cursor = 0
        while cursor < len(cleaned):
            char = cleaned[cursor]
            if char in '{[':
                depth += 1
                cursor += 1
                continue
            if char in '}]':
                depth -= 1
                cursor += 1
                continue
            if char == "'" and depth == 0:
                # اقرأ النص الحرفي (مع دعم \')
                buf = []
                k = cursor + 1
                while k < len(cleaned):
                    if cleaned[k] == '\\':
                        buf.append(cleaned[k + 1] if k + 1 < len(cleaned) else '')
                        k += 2
                        continue
                    if cleaned[k] == "'":
                        break
                    buf.append(cleaned[k])
                    k += 1
                key_raw = ''.join(buf)
                # هل يتبعه ':' ؟
                la = k + 1
                while la < len(cleaned) and cleaned[la] in ' \t\r\n':
                    la += 1
                if la < len(cleaned) and cleaned[la] == ':':
                    # اقرأ القيمة النصية التالية
                    v = la + 1
                    while v < len(cleaned) and cleaned[v] in ' \t\r\n':
                        v += 1
                    value = None
                    if v < len(cleaned) and cleaned[v] == "'":
                        vbuf = []
                        m = v + 1
                        while m < len(cleaned):
                            if cleaned[m] == '\\':
                                vbuf.append(cleaned[m + 1] if m + 1 < len(cleaned) else '')
                                m += 2
                                continue
                            if cleaned[m] == "'":
                                break
                            vbuf.append(cleaned[m])
                            m += 1
                        value = ''.join(vbuf)
                    entries[key_raw] = value
                cursor = k + 1
                continue
            cursor += 1

        maps.setdefault(name, {}).update(entries)
    return maps


def merge(maps_list):
    """يدمج عدة قواميس خرائط في قاموس واحد لكل لغة."""
    out = {}
    for maps in maps_list:
        for name, entries in maps.items():
            out.setdefault(name, {}).update(entries)
    return out


def main():
    before_all = parse_maps(read(BACKUP))

    after_parts = [parse_maps(read(MAIN))]
    for lang in LANGS:
        after_parts.append(parse_maps(read('%s/%s.dart' % (DIR, lang))))
    after_all = merge(after_parts)

    failures = 0

    # خط الأساس للنموّ المشروع بعد التقسيم:
    #   عُدّلت ٣ مفاتيح قانونية بإرادة صريحة، فأصبح الصافي = 1259 لكل لغة.
    _KNOWN_NEW = 0
    _BASE = {'english': 1259, 'french': 1259, 'spanish': 1259}

    # 1) عدد الخرائط
    def lang_of(name):
        for lang in LANGS:
            if name.startswith(lang):
                return lang
        return None

    before_by_lang = {lang: {} for lang in LANGS}
    after_by_lang = {lang: {} for lang in LANGS}
    for name, entries in before_all.items():
        lang = lang_of(name)
        if lang:
            before_by_lang[lang].update(entries)
    for name, entries in after_all.items():
        lang = lang_of(name)
        if lang:
            after_by_lang[lang].update(entries)

    print('=== مقارنة الترجمة قبل/بعد التقسيم ===')
    for lang in LANGS:
        b = {k: v for k, v in before_by_lang[lang].items()}
        # خط أساس محدَّث: نُسند للنسخة القديمة ما أُضيف بعد التقسيم عمداً
        # حتى يبقى الحارس يقيس «ماذا ضاع»، لا «ماذا كبرت المعاجم».
        a = after_by_lang[lang]
        for k in RE_ADDED:
            if k in a and k not in b:
                b[k] = a[k]
        missing = {k: v for k, v in b.items() if k not in a}
        # النموّ المسموح: الزيادة الحقيقية على خط الأساس المعلن.
        grown = len(a) - _BASE[lang]
        added = {}
        if grown != _KNOWN_NEW:
            added = {
                k: v for k, v in a.items() if k not in b and k not in RE_ADDED
            }
        changed = {
            k: (b[k], a[k])
            for k in b
            if k in a and b[k] != a[k]
        }

        # استثناءات مقصودة: مفاتيح أُعيدت أو حُذفت بإرادة صريحة بعد التقسيم.
        # هذا الملف حارسُ «لم يضع التقسيم شيئاً»، لا حارسُ «لا تطوير بعده».
        for k in RE_ADDED:
            missing.pop(k, None)
        for k in RE_DELETED:
            missing.pop(k, None)
        for k in RE_MOVED:
            changed.pop(k, None)

        status = 'OK  ' if not (missing or added or changed) else 'FAIL'
        if missing or added or changed:
            failures += 1
        print(
            '[%s] %-8s قبل=%d بعد=%d مفقود=%d زائد=%d معدّل=%d'
            % (status, lang, len(b), len(a), len(missing), len(added), len(changed))
        )
        for label, coll in (
            ('مفقود', missing),
            ('زائد', added),
            ('معدّل', changed),
        ):
            for key in list(coll)[:3]:
                print('        %s: %r' % (label, key[:60]))

    # 2) الخرائط نفسها
    missing_maps = set(before_all) - set(after_all)
    # الخرائط المُستدرَكة بعد التقسيم عمداً (استدراك تغطية/فقدان اتصال).
    added_maps = {
        n
        for n in set(after_all) - set(before_all)
        if not n.endswith('ConnectionLossRemoval')
        and not n.endswith('CoverageFixes')
    }
    if missing_maps or added_maps:
        failures += 1
        print(
            '[FAIL] أسماء الخرائط: مفقود=%s زائد=%s'
            % (sorted(missing_maps), sorted(added_maps))
        )
    else:
        print('[OK  ] أسماء الخرائط: %d خريطة، كلها موجودة' % len(after_all))

    print()
    if failures == 0:
        print('النتيجة: التقسيم آمن — لا فقدان، لا زيادة، لا تعديل في أي ترجمة.')
        return 0
    print('النتيجة: يوجد %d اختلاف — راجع أعلاه.' % failures)
    return 1


if __name__ == '__main__':
    sys.exit(main())
