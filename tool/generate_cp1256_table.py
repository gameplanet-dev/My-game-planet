# -*- coding: utf-8 -*-
"""يولّد جدول CP1256 داخل `tool/cp1256_mojibake_check.dart`.

**لماذا مُولِّد لا جدول مكتوب؟** لأن الجدول المكتوب بيد يُخطئ في محرف واحد
فيصير الحارس **أعمى جزئياً** — وهو أسوأ من غيابه، لأنه يبقى يشهد «سليم».

الاستعمال: python tool/generate_cp1256_table.py
"""
import io
import os
import re
import sys

TARGET = 'tool/cp1256_mojibake_check.dart'
PLACEHOLDER = '// __TABLE_ROWS__'


def rows():
    out = []
    for byte in range(0x80, 0x100):
        try:
            char = bytes([byte]).decode('cp1256')
        except UnicodeDecodeError:
            continue  # بايت غير معرّف في CP1256
        out.append('  0x%02X: 0x%04X,' % (byte, ord(char)))
    return out


def main():
    if not os.path.exists(TARGET):
        print('لا يوجد %s' % TARGET)
        return 1
    with io.open(TARGET, encoding='utf-8', newline='') as handle:
        text = handle.read()
    table = '\n'.join(rows())
    if PLACEHOLDER in text:
        text = text.replace(PLACEHOLDER, table)
    else:
        # إعادة التوليد: نستبدل جسم الجدول القائم.
        text = re.sub(
            r'(const Map<int, int> cp1256ToUnicode = <int, int>\{\n).*?(\n\};)',
            lambda m: m.group(1) + table + m.group(2),
            text,
            flags=re.S,
        )
    with io.open(TARGET, 'w', encoding='utf-8', newline='') as handle:
        handle.write(text)
    print('كُتب الجدول: %d مدخلاً' % len(rows()))
    return 0


if __name__ == '__main__':
    sys.exit(main())
