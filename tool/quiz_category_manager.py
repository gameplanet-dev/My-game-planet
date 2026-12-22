#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
GamePlanet - Clash of Geniuses Category Manager
================================================
أداة إدارة وربط مجالات الأسئلة في لعبة صراع العباقرة
- يدعم التثبيت والربط بالخادم وفلاتر (Install)
- يدعم تحديث الأسئلة (Update)
- يدعم التراجع وحذف المجال بالكامل (Rollback)
- يدعم الفحص والتأكد من سلامة الأسئلة (Validate)

يمكن تشغيل هذا السكريبت من داخل مجلد أي مجال مباشرة (مثل: questions/history/)
أو تشغيله من جذر المشروع.
"""

import os
import sys
import json
import re
from pathlib import Path

if sys.stdout.encoding and sys.stdout.encoding.lower() != 'utf-8':
    try:
        sys.stdout.reconfigure(encoding='utf-8')
    except Exception:
        pass


def find_project_root(start_dir: Path) -> Path:
    """البحث الذاتي عن المجلد الرئيسي لمشروع GamePlanet."""
    cur = start_dir.resolve()
    for parent in [cur] + list(cur.parents):
        pubspec = parent / 'pubspec.yaml'
        wrangler = parent / 'agora_token_worker' / 'wrangler.toml'
        if pubspec.exists() and wrangler.exists():
            return parent

    # مسار احتياطي افتراضي
    default_path = Path(r"c:\Users\Oussa\StudioProjects\GamePlanet_source_with_out_ads")
    if default_path.exists() and (default_path / 'pubspec.yaml').exists():
        return default_path

    print("❌ خطأ: تعذر العثور على المجلد الرئيسي لمشروع GamePlanet!")
    sys.exit(1)


def find_package_root(project_root: Path) -> Path:
    """البحث عن مجلد حزمة اللعبة الخارجية إن وجد."""
    candidate = Path(r"C:\GamePlanetPackages\clash-of-geniuses")
    if candidate.exists() and (candidate / 'game-package.json').exists():
        return candidate
    alt = project_root.parent / 'GamePlanetPackages' / 'clash-of-geniuses'
    if alt.exists():
        return alt
    return None


def detect_category_dir(start_dir: Path) -> Path:
    """اكتشاف مجلد المجال ومساره."""
    # 1. فحص مجلد العمل الحالي أولاً (CWD)
    cwd = Path.cwd().resolve()
    if (cwd / 'arabic.json').exists() or (cwd / 'english.json').exists():
        return cwd

    # 2. فحص مجلد وجود السكربت نفسه
    if (start_dir / 'arabic.json').exists() or (start_dir / 'english.json').exists():
        return start_dir.resolve()

    # 3. إذا كنا في مجلد questions الرئيسي
    target_root = start_dir if start_dir.name == 'questions' else (cwd if cwd.name == 'questions' else None)
    if target_root:
        subdirs = [d for d in target_root.iterdir() if d.is_dir()]
        if subdirs:
            print("\nالمجالات المتوفرة داخل مجلد questions:")
            for idx, d in enumerate(subdirs, 1):
                print(f"  [{idx}] {d.name}")
            try:
                choice = int(input("\nاختر رقم المجال: "))
                return subdirs[choice - 1].resolve()
            except (ValueError, IndexError):
                print("اختيار غير صالح.")
                sys.exit(1)

    return start_dir.resolve()


def load_category_meta(category_dir: Path) -> dict:
    """قراءة أو استنتاج أو طلب أسماء المجال باللغات الأربع."""
    meta_file = category_dir / 'category.json'
    if meta_file.exists():
        try:
            with open(meta_file, 'r', encoding='utf-8') as f:
                return json.load(f)
        except Exception:
            pass

    # استنتاج تلقائي من أول سؤال
    folder_id = category_dir.name.lower().replace(' ', '_').replace('-', '_')
    names = {'ar': '', 'en': '', 'fr': '', 'es': ''}

    for lang, fname in [('ar', 'arabic.json'), ('en', 'english.json'), ('fr', 'french.json'), ('es', 'spanish.json')]:
        fpath = category_dir / fname
        if fpath.exists():
            try:
                with open(fpath, 'r', encoding='utf-8') as f:
                    data = json.load(f)
                    if data and isinstance(data, list) and 'category' in data[0]:
                        names[lang] = data[0]['category'].strip()
            except Exception:
                pass

    # إن كانت بعض الأسماء فارغة أو يفضل تأكيدها
    if not all(names.values()):
        print(f"\nيرجى إدخال أسماء المجال «{folder_id}» باللغات الأربع:")
        if not names['ar']:
            names['ar'] = input("اسم المجال بالعربية (مثال: التاريخ والحضارات): ").strip()
        if not names['en']:
            names['en'] = input("اسم المجال بالإنجليزية (Example: History & Civilizations): ").strip()
        if not names['fr']:
            names['fr'] = input("اسم المجال بالفرنسية (Exemple: Histoire et civilisations): ").strip()
        if not names['es']:
            names['es'] = input("اسم المجال بالإسبانية (Ejemplo: Historia y civilizaciones): ").strip()

    meta = {
        'id': folder_id,
        'names': names
    }

    # حفظ category.json لتسهيل التكرار مستقبلاً
    try:
        with open(meta_file, 'w', encoding='utf-8') as f:
            json.dump(meta, f, ensure_ascii=False, indent=2)
    except Exception:
        pass

    return meta


def validate_and_pack_questions(category_dir: Path) -> list:
    """فحص وتجميع الأسئلة في بنية مضغوطة عالية الأداء."""
    langs = ['arabic', 'english', 'french', 'spanish']
    data = {}
    for lang in langs:
        fpath = category_dir / f"{lang}.json"
        if not fpath.exists():
            print(f"❌ خطأ: الملف المطلوب غير موجود: {fpath.name}")
            return None
        try:
            with open(fpath, 'r', encoding='utf-8') as f:
                data[lang] = json.load(f)
        except Exception as e:
            print(f"❌ خطأ في قراءة {fpath.name}: {e}")
            return None

    count = len(data['arabic'])
    for lang in langs:
        if len(data[lang]) != count:
            print(f"❌ خطأ: عدم تطابق عدد الأسئلة! arabic={count}, {lang}={len(data[lang])}")
            return None

    packed = []
    for i in range(count):
        q_ar = data['arabic'][i]
        q_en = data['english'][i]
        q_fr = data['french'][i]
        q_es = data['spanish'][i]

        qid = q_ar.get('id', f"q_{i+1}")
        target_ans = i % 3

        def align_opts(q_obj):
            current_ans = q_obj.get('answer', 0)
            opts = list(q_obj.get('options', []))
            if len(opts) != 3:
                return None
            correct = opts[current_ans]
            wrongs = [opt for idx, opt in enumerate(opts) if idx != current_ans]
            new_opts = [None, None, None]
            new_opts[target_ans] = correct
            w_idx = 0
            for j in range(3):
                if j != target_ans:
                    new_opts[j] = wrongs[w_idx]
                    w_idx += 1
            return new_opts

        opts_ar = align_opts(q_ar)
        opts_en = align_opts(q_en)
        opts_fr = align_opts(q_fr)
        opts_es = align_opts(q_es)

        if not opts_ar or not opts_en or not opts_fr or not opts_es:
            print(f"❌ خطأ: السؤال {qid} لا يحتوي على 3 خيارات بالضبط!")
            return None

        packed.append({
            'id': qid,
            'a': target_ans,
            't': {
                'ar': [q_ar.get('question', ''), opts_ar],
                'en': [q_en.get('question', ''), opts_en],
                'fr': [q_fr.get('question', ''), opts_fr],
                'es': [q_es.get('question', ''), opts_es]
            }
        })

    return packed


def install_category(project_root: Path, package_root: Path, category_dir: Path):
    """تثبيت وربط المجال بالكامل في الخادم والتطبيق."""
    meta = load_category_meta(category_dir)
    cat_id = meta['id']
    names = meta['names']

    print(f"\n🚀 بدء تثبيت وربط المجال: {cat_id}")
    print(f"  - بالعربية: {names['ar']}")
    print(f"  - بالإنجليزية: {names['en']}")
    print(f"  - بالفرنسية: {names['fr']}")
    print(f"  - بالإسبانية: {names['es']}")

    packed = validate_and_pack_questions(category_dir)
    if packed is None:
        return False

    print(f"✓ تم التحقق بنجاح من {len(packed)} سؤالاً متطابقاً باللغات الأربع.")

    # 1. كتابة ملف البيانات data/<cat_id>.js في الـ Worker
    js_content = f"// Question bank for category: {cat_id}\nexport default " + json.dumps(packed, ensure_ascii=False) + ";\n"

    dest_dirs = [
        project_root / 'agora_token_worker' / 'src' / 'imported_games' / 'clash-of-geniuses' / 'data'
    ]
    if package_root and (package_root / 'worker').exists():
        dest_dirs.append(package_root / 'worker' / 'data')

    for d in dest_dirs:
        d.mkdir(parents=True, exist_ok=True)
        out_file = d / f"{cat_id}.js"
        with open(out_file, 'w', encoding='utf-8') as f:
            f.write(js_content)
        print(f"✓ تم توليد وتحديث بنك الأسئلة في: {out_file.relative_to(project_root) if project_root in out_file.parents else out_file}")

    # 2. تسجيل المجال في categories_registry.js
    registry_files = [
        project_root / 'agora_token_worker' / 'src' / 'imported_games' / 'clash-of-geniuses' / 'categories_registry.js'
    ]
    if package_root and (package_root / 'worker' / 'categories_registry.js').exists():
        registry_files.append(package_root / 'worker' / 'categories_registry.js')

    import_line = f"import {cat_id}Bank from './data/{cat_id}.js';"
    map_line = f"  {cat_id}: {cat_id}Bank,"

    for rf in registry_files:
        if not rf.exists():
            continue
        with open(rf, 'r', encoding='utf-8') as f:
            content = f.read()

        if import_line not in content:
            content = content.replace("// CATEGORY_IMPORTS", f"{import_line}\n// CATEGORY_IMPORTS")
            content = content.replace("// CATEGORY_MAP", f"{map_line}\n  // CATEGORY_MAP")
            with open(rf, 'w', encoding='utf-8') as f:
                f.write(content)
            print(f"✓ تم تسجيل المجال في الخادم: {rf.name}")

    # 3. تسجيل المجال في categories.dart في فلاتر
    dart_cat_files = [
        project_root / 'lib' / 'src' / 'features' / 'games' / 'imported' / 'clash-of-geniuses' / 'categories.dart'
    ]
    if package_root and (package_root / 'flutter' / 'categories.dart').exists():
        dart_cat_files.append(package_root / 'flutter' / 'categories.dart')

    dart_entry = f"  QuizCategory(\n    id: '{cat_id}',\n    arabicName: '{names['ar']}',\n  ),"

    for df in dart_cat_files:
        if not df.exists():
            continue
        with open(df, 'r', encoding='utf-8') as f:
            content = f.read()

        if f"'{cat_id}'" not in content:
            content = content.replace("// CATEGORY_REGISTRY", f"{dart_entry}\n  // CATEGORY_REGISTRY")
            with open(df, 'w', encoding='utf-8') as f:
                f.write(content)
            print(f"✓ تم تسجيل المجال في قائمة فلاتر: {df.name}")

    # 4. إضافة الترجمات لملفات اللغات في فلاتر
    ar_key = names['ar']
    loc_targets = [
        (project_root / 'lib' / 'src' / 'core' / 'l10n' / 'strings' / 'english.dart', names['en']),
        (project_root / 'lib' / 'src' / 'core' / 'l10n' / 'strings' / 'french.dart', names['fr']),
        (project_root / 'lib' / 'src' / 'core' / 'l10n' / 'strings' / 'spanish.dart', names['es']),
    ]
    for lf, translation in loc_targets:
        if not lf.exists():
            continue
        with open(lf, 'r', encoding='utf-8') as f:
            content = f.read()
        if f"'{ar_key}'" not in content:
            # إضافة المفتاح قبل نهاية المعجم '};'
            clean_tr = translation.replace("'", "\\'")
            ins = f"  '{ar_key}': '{clean_tr}',\n"
            idx = content.rfind('};')
            if idx != -1:
                content = content[:idx] + ins + content[idx:]
                with open(lf, 'w', encoding='utf-8') as f:
                    f.write(content)
                print(f"✓ أُضيفت ترجمة المجال إلى {lf.name}")

    # وإلى strings.json في حزمة اللعبة
    if package_root:
        str_json_file = package_root / 'flutter' / 'strings.json'
        if str_json_file.exists():
            try:
                with open(str_json_file, 'r', encoding='utf-8') as f:
                    str_data = json.load(f)
                if ar_key not in str_data:
                    str_data[ar_key] = {
                        "en": names['en'],
                        "fr": names['fr'],
                        "es": names['es']
                    }
                    with open(str_json_file, 'w', encoding='utf-8') as f:
                        json.dump(str_data, f, ensure_ascii=False, indent=2)
                    print(f"✓ حُدّث ملف الترجمة strings.json في الحزمة.")
            except Exception as e:
                print(f"ملاحظة: تعذر تحديث strings.json: {e}")

    # حفظ ملف التثبيت
    installed_record = category_dir / '.category_installed.json'
    with open(installed_record, 'w', encoding='utf-8') as f:
        json.dump(meta, f, ensure_ascii=False, indent=2)

    print("\n🎉 تم تثبيت المجال وربطه بالكامل بنجاح تام!")
    print("الخطوات التالية:")
    print("1. لنشر الخادم: توجه إلى agora_token_worker وشغل `npx wrangler deploy`")
    print("2. لبناء التطبيق: شغل `flutter build apk` كالمعتاد.")
    return True


def update_category(project_root: Path, package_root: Path, category_dir: Path):
    """تحديث أسئلة المجال الحالي."""
    meta = load_category_meta(category_dir)
    cat_id = meta['id']
    print(f"\n🔄 تحديث أسئلة المجال: {cat_id}")

    packed = validate_and_pack_questions(category_dir)
    if packed is None:
        return False

    js_content = f"// Question bank for category: {cat_id}\nexport default " + json.dumps(packed, ensure_ascii=False) + ";\n"

    dest_dirs = [
        project_root / 'agora_token_worker' / 'src' / 'imported_games' / 'clash-of-geniuses' / 'data'
    ]
    if package_root and (package_root / 'worker').exists():
        dest_dirs.append(package_root / 'worker' / 'data')

    for d in dest_dirs:
        d.mkdir(parents=True, exist_ok=True)
        out_file = d / f"{cat_id}.js"
        with open(out_file, 'w', encoding='utf-8') as f:
            f.write(js_content)
        print(f"✓ تم تحديث بنك الأسئلة ({len(packed)} سؤال): {out_file.name}")

    print("\n✓ تم تحديث أسئلة المجال بنجاح!")
    return True


def rollback_category(project_root: Path, package_root: Path, category_dir: Path):
    """التراجع وحذف المجال من الخادم والتطبيق."""
    meta = load_category_meta(category_dir)
    cat_id = meta['id']
    ar_name = meta['names']['ar']

    print(f"\n⚠️ بدء التراجع وحذف المجال: {cat_id} ({ar_name})")

    # 1. حذف ملف data/<cat_id>.js
    files_to_remove = [
        project_root / 'agora_token_worker' / 'src' / 'imported_games' / 'clash-of-geniuses' / 'data' / f"{cat_id}.js"
    ]
    if package_root:
        files_to_remove.append(package_root / 'worker' / 'data' / f"{cat_id}.js")

    for f in files_to_remove:
        if f.exists():
            f.unlink()
            print(f"✓ حُذف ملف بنك الأسئلة: {f.name}")

    # 2. تنظيف categories_registry.js
    registry_files = [
        project_root / 'agora_token_worker' / 'src' / 'imported_games' / 'clash-of-geniuses' / 'categories_registry.js'
    ]
    if package_root and (package_root / 'worker' / 'categories_registry.js').exists():
        registry_files.append(package_root / 'worker' / 'categories_registry.js')

    import_line = f"import {cat_id}Bank from './data/{cat_id}.js';\n"
    map_line = f"  {cat_id}: {cat_id}Bank,\n"

    for rf in registry_files:
        if not rf.exists():
            continue
        with open(rf, 'r', encoding='utf-8') as f:
            content = f.read()
        content = content.replace(import_line, '')
        content = content.replace(map_line, '')
        with open(rf, 'w', encoding='utf-8') as f:
            f.write(content)
        print(f"✓ أُزيل التسجيل من: {rf.name}")

    # 3. تنظيف categories.dart
    dart_cat_files = [
        project_root / 'lib' / 'src' / 'features' / 'games' / 'imported' / 'clash-of-geniuses' / 'categories.dart'
    ]
    if package_root and (package_root / 'flutter' / 'categories.dart').exists():
        dart_cat_files.append(package_root / 'flutter' / 'categories.dart')

    for df in dart_cat_files:
        if not df.exists():
            continue
        with open(df, 'r', encoding='utf-8') as f:
            content = f.read()
        pattern = rf"\n\s*QuizCategory\(\s*id:\s*['\"]{re.escape(cat_id)}['\"],[\s\S]*?\),"
        content = re.sub(pattern, "", content)
        with open(df, 'w', encoding='utf-8') as f:
            f.write(content)
        print(f"✓ أُزيل المجال من: {df.name}")

    # 4. تنظيف ملفات الترجمة
    loc_targets = [
        project_root / 'lib' / 'src' / 'core' / 'l10n' / 'strings' / 'english.dart',
        project_root / 'lib' / 'src' / 'core' / 'l10n' / 'strings' / 'french.dart',
        project_root / 'lib' / 'src' / 'core' / 'l10n' / 'strings' / 'spanish.dart',
    ]
    for lf in loc_targets:
        if not lf.exists():
            continue
        with open(lf, 'r', encoding='utf-8') as f:
            lines = f.readlines()
        lines = [l for l in lines if f"'{ar_name}':" not in l]
        with open(lf, 'w', encoding='utf-8') as f:
            f.writelines(lines)
        print(f"✓ أُزيلت الترجمة من {lf.name}")

    # حذف سجل التثبيت إن وجد
    installed_record = category_dir / '.category_installed.json'
    if installed_record.exists():
        installed_record.unlink()

    print(f"\n✓ تم التراجع وحذف المجال «{cat_id}» بنجاح ونظافة تامة!")
    return True


def main():
    script_dir = Path(__file__).resolve().parent
    project_root = find_project_root(script_dir)
    package_root = find_package_root(project_root)
    # التحقق من وسائط سطر الأوامر إن وُجدت
    category_dir = None
    action = None
    for arg in sys.argv[1:]:
        low = arg.lower()
        if low in ['install', 'add', 'link']:
            action = 'install'
        elif low in ['update', 'refresh']:
            action = 'update'
        elif low in ['rollback', 'remove', 'delete']:
            action = 'rollback'
        elif low in ['validate', 'check']:
            action = 'validate'
        elif Path(arg).exists() and Path(arg).is_dir():
            category_dir = Path(arg).resolve()

    if not category_dir:
        category_dir = detect_category_dir(script_dir)

    if not action:
        meta = load_category_meta(category_dir)
        print("=" * 66)
        print("🎮 GamePlanet - Clash of Geniuses Category Manager")
        print("=" * 66)
        print(f"المجلد الحالي : {category_dir}")
        print(f"المجال المستهدف: {meta['id']} ({meta['names'].get('ar', '')})")
        print("=" * 66)
        print("[1] تثبيت وربط هذا المجال بالخادم والتطبيق (Install)")
        print("[2] تحديث أسئلة هذا المجال (Update Questions)")
        print("[3] التراجع وحذف هذا المجال بالكامل (Rollback)")
        print("[4] فحص سلامة وتطابق الأسئلة فقط (Validate Only)")
        print("[0] خروج (Exit)")
        print("=" * 66)
        try:
            choice = input("اختر رقم العملية [0-4]: ").strip()
        except (KeyboardInterrupt, EOFError):
            print("\nإلغاء.")
            return

        actions_map = {
            '1': 'install',
            '2': 'update',
            '3': 'rollback',
            '4': 'validate',
            '0': 'exit'
        }
        action = actions_map.get(choice)

    if action == 'install':
        install_category(project_root, package_root, category_dir)
    elif action == 'update':
        update_category(project_root, package_root, category_dir)
    elif action == 'rollback':
        rollback_category(project_root, package_root, category_dir)
    elif action == 'validate':
        print(f"\n🔍 جاري فحص الأسئلة في: {category_dir}")
        packed = validate_and_pack_questions(category_dir)
        if packed:
            print(f"✓ ممتاز! جميع الأسئلة ({len(packed)} سؤال) متطابقة وسليمة 100% باللغات الأربع.")
    elif action == 'exit':
        print("تم الخروج.")
    else:
        print("اختيار غير معروف.")


if __name__ == '__main__':
    main()
