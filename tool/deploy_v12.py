#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
deploy_v12.py - نشر Game Planet v12 بضغطة واحدة (بدون بناء APK وبدون لمس التوقيع).

كيف تشغّله (أي طريقة منها):
  - انقر مرتين على الملف، أو
  - في Android Studio: افتح الملف واضغط Run / أو من Terminal:  python tool/deploy_v12.py

ماذا يحدث:
  1) فحص شامل للقراءة فقط: الأدوات، تسجيلات الدخول، المشروع، الإصدارات،
     الاختبارات، أسرار الـ Worker، الحالة الحية، الفهارس، صفحات hosting، ترحيل المستخدمين (تجربة جافة).
  2) ملخص احترافي للخطة وأي مشاكل.
  3) سؤال واحد: اكتب 1 ثم Enter فتُنفَّذ كل الأوامر بالترتيب. أي شيء آخر = إلغاء.
  4) يتوقف عند أول فشل برسالة واضحة، وينتهي بتقرير نهائي (ويُحفظ في deploy_logs/).

خيارات:
  --dry-run          يعرض الخطة فقط: لا أوامر، لا كتابة ملفات، لا اتصال.
  --check            الفحص والملخص فقط، دون سؤال التنفيذ.
  --gated-only       ينفّذ فقط الخطوتين المشروطتين (قواعد Firestore ثم الترحيل) بعد أن يجتازا البوابة.
  --skip-tests       يتخطى flutter test و flutter analyze في الفحص (غير مُستحسن).
  --status-url URL   أساس رابط الـ Worker لقراءة /v1/app/status.
  --support-email E  بريد الدعم لاستبدال SUPPORT_EMAIL_PLACEHOLDER في صفحات hosting.
  --no-color         بلا ألوان.

ما لا يفعله هذا السكربت أبداً:
  - لا يبني APK/AAB ولا يستدعي gradle.
  - لا يلمس release-signing-secrets ولا key.properties ولا keystore ولا بصمات SHA ولا google-services.json.
  - لا يغيّر وضع الصيانة (يقرأه فقط).
  - لا يضبط أسرار wrangler (يقرأ قائمة الأسماء فقط).
  - لا يحذف أي ملف (نسخة hosting القديمة تُحفظ باسم .bak).
"""
import argparse
import datetime
import json
import os
import re
import shutil
import subprocess
import sys
import time
import urllib.request

PROJECT_ID = "game-planet-20e91"
EXPECTED_APP_VERSION = "1.0.6"
EXPECTED_BUILD = "8"
PLACEHOLDER = "SUPPORT_EMAIL_PLACEHOLDER"
TEXT_EXT = (".html", ".htm", ".txt", ".json", ".js", ".css", ".xml", ".md", ".svg")

_here = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(_here) if os.path.basename(_here).lower() == "tool" else _here
WORKER_DIR = os.path.join(ROOT, "agora_token_worker")
HOSTING_SRC = os.path.join(ROOT, "hosting_pages")
FIREBASE_PUBLIC = os.path.join(ROOT, "firebase_public")
INDEXES_FILE = os.path.join(ROOT, "firestore.indexes.json")
LOG_DIR = os.path.join(ROOT, "deploy_logs")

# كلمات ممنوعة في أي أمر ضمن الخطة (فحص ذاتي قبل التنفيذ)
FORBIDDEN = ("flutter build", "assemble", "appbundle", "bundlerelease", "gradlew", ".apk", ".aab",
             "secret put", "secret bulk", "secret delete", "key.properties", "keystore",
             "google-services", "release-signing", "maintenance")

ARGS = None
DRY = False
USE_COLOR = False
LOG = []
STATUS_URL = None
STATUS_INFO = None
SUPPORT_EMAIL = None
PRE = {"backfill_ok": False, "backfill_reason": "لم يُفحص", "backfill_out": ""}


# ------------------------------------------------------------------ إخراج
class C:
    R = "\033[0m"; B = "\033[1m"; RED = "\033[31m"; GRN = "\033[32m"
    YEL = "\033[33m"; CYN = "\033[36m"; DIM = "\033[2m"


def col(code, s):
    return f"{code}{s}{C.R}" if USE_COLOR else s


def say(msg=""):
    LOG.append(re.sub(r"\033\[[0-9;]*m", "", str(msg)))
    print(msg, flush=True)


def head(title):
    say("")
    say(col(C.B + C.CYN, "=" * 64))
    say(col(C.B + C.CYN, title))
    say(col(C.B + C.CYN, "=" * 64))


def ok(m): say(col(C.GRN, "  [ OK ] ") + m)
def warn(m): say(col(C.YEL, "  [ !! ] ") + m)
def bad(m): say(col(C.RED, "  [ XX ] ") + m)
def info(m): say(col(C.DIM, "         ") + m)


def setup_console():
    global USE_COLOR
    for s in (sys.stdout, sys.stderr):
        try:
            s.reconfigure(encoding="utf-8", errors="replace")
        except Exception:
            pass
    if os.name == "nt":
        try:
            os.system("chcp 65001 >nul 2>&1")
            os.system("")  # يفعّل ألوان ANSI في ويندوز 10+
        except Exception:
            pass
    want = sys.stdout.isatty() or os.environ.get("TERMINAL_EMULATOR", "").startswith("JetBrains") \
        or os.environ.get("FORCE_COLOR")
    USE_COLOR = bool(want) and not os.environ.get("NO_COLOR") and not (ARGS and ARGS.no_color)


def pause_if_own_window():
    """عند النقر المزدوج على ويندوز تُغلق النافذة فوراً؛ ننتظر Enter."""
    if os.name != "nt":
        return
    try:
        import ctypes
        arr = (ctypes.c_uint * 4)()
        n = ctypes.windll.kernel32.GetConsoleProcessList(arr, 4)
        if n <= 2:
            input("\nاضغط Enter لإغلاق النافذة...")
    except Exception:
        pass


# ------------------------------------------------------------------ تشغيل الأوامر
def run_cmd(cmd, cwd=None, live=False, timeout=None):
    """يشغّل أمراً (نص). يرجع (code, output). لا يرمي استثناء. stdin مغلق كي لا يعلق."""
    LOG.append(f"$ {cmd}" + (f"   (cwd={cwd})" if cwd else ""))
    if live:
        say(col(C.DIM, f"  $ {cmd}"))
    env = dict(os.environ)
    env["FORCE_COLOR"] = "0"
    env["CI"] = env.get("CI", "")  # لا نفرض CI
    try:
        p = subprocess.Popen(cmd, cwd=cwd, shell=True, stdin=subprocess.DEVNULL,
                             stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
                             text=True, encoding="utf-8", errors="replace", env=env)
    except OSError as e:
        return 127, str(e)
    lines = []
    start = time.time()
    try:
        for line in p.stdout:
            lines.append(line)
            if live:
                print("    " + line.rstrip("\n"), flush=True)
            if timeout and time.time() - start > timeout:
                p.kill()
                lines.append("\n[timeout]\n")
                break
        p.wait()
    except KeyboardInterrupt:
        p.kill()
        raise
    out = "".join(lines)
    if not live:
        LOG.append(out[-4000:])
    else:
        LOG.append(out[-8000:])
    return p.returncode, out


def tail(out, n=25):
    ls = [l for l in out.strip().splitlines() if l.strip()]
    return "\n".join("         | " + l for l in ls[-n:])


def have(tool):
    return shutil.which(tool) is not None


def vt(s):
    nums = re.findall(r"\d+", str(s or ""))[:3]
    return tuple(int(x) for x in nums) + (0,) * (3 - len(nums)) if nums else None


# ------------------------------------------------------------------ قراءات
def read(path):
    try:
        with open(path, encoding="utf-8", errors="ignore") as f:
            return f.read()
    except OSError:
        return ""


def expected_secrets():
    names = set()
    pat = re.compile(r"(?:c\.env|env|context\.env)\.([A-Z][A-Z0-9_]+)")
    for base, _d, files in os.walk(WORKER_DIR):
        if "node_modules" in base or ".wrangler" in base:
            continue
        for f in files:
            if f.endswith((".js", ".ts", ".mjs")):
                names.update(pat.findall(read(os.path.join(base, f))))
    return sorted(names)


def toml_plain_vars():
    """أسماء المتغيرات العادية وروابط DO المعرّفة في wrangler.toml (ليست أسراراً)."""
    txt = read(os.path.join(WORKER_DIR, "wrangler.toml"))
    return set(re.findall(r"^\s*([A-Z][A-Z0-9_]+)\s*=", txt, re.M)) | set(
        re.findall(r'^\s*name\s*=\s*"([A-Z][A-Z0-9_]+)"', txt, re.M)
    )


def worker_name():
    m = re.search(r'^\s*name\s*=\s*"([^"]+)"', read(os.path.join(WORKER_DIR, "wrangler.toml")), re.M)
    return m.group(1) if m else None


def parse_status(body):
    try:
        data = json.loads(body)
    except ValueError:
        return None
    if not isinstance(data, dict):
        return None
    flat = {}
    for k, v in data.items():
        if isinstance(v, dict):
            for k2, v2 in v.items():
                flat[str(k2).lower()] = v2
        else:
            flat[str(k).lower()] = v

    def pick(*names):
        for n in names:
            if n in flat:
                return flat[n]
        return None
    maint = None
    for k, v in data.items():
        if "maintenance" in str(k).lower():
            maint = v.get("enabled") if isinstance(v, dict) else v
    if maint is None:
        maint = pick("maintenance", "maintenancemode", "maintenance_mode")
    if isinstance(maint, str):
        maint = {"true": True, "false": False}.get(maint.strip().lower())
    if not isinstance(maint, bool):
        st = str(pick("status") or "").strip().lower()
        if st == "maintenance":
            maint = True
        elif st in ("online", "updaterequired"):
            maint = False
        else:
            maint = None
    return {"latest": pick("latest", "latestversion", "latest_version", "gameplan_latest_version"),
            "min_supported": pick("minimumsupportedversion", "min_supported", "minsupported", "minimum", "min_version",
                                  "gameplan_min_supported_version"),
            "maintenance": maint, "raw": body}


def fetch_status():
    """قراءة فقط. يرجع (info|None, error|None)."""
    if not STATUS_URL:
        return None, "لم يُحدَّد رابط الـ Worker"
    url = STATUS_URL.rstrip("/") + "/v1/app/status"
    try:
        req = urllib.request.Request(
            url,
            headers={"User-Agent": "GamePlanet-Deploy/1.0", "Accept": "application/json"},
        )
        with urllib.request.urlopen(req, timeout=30) as r:
            body = r.read().decode("utf-8", "replace")
    except Exception as e:
        return None, f"تعذّرت قراءة {url}: {e}"
    inf = parse_status(body)
    if not inf:
        return None, "استجابة /v1/app/status ليست JSON مفهوماً"
    return inf, None


def gate_state(inf):
    """بوابة القواعد: (مسموح؟, السبب).
    القواعد (v7/v9) تكسر الإصدارات الأقدم من 1.0.6+8. لا تُنشر إلا إذا ثبت أنه لا مستخدم حي
    على إصدار قديم: التحديث الإجباري يرفع الحد الأدنى إلى 1.0.6 أو أكثر، أو وضع الصيانة مفعّل
    (فلا أحد يستعمل التطبيق أصلاً)."""
    if not inf:
        return False, "حالة /v1/app/status غير متوفرة فلا يمكن التحقق من الإصدار الحي"
    exp = vt(EXPECTED_APP_VERSION)
    latest, mn, mt = vt(inf.get("latest")), vt(inf.get("min_supported")), inf.get("maintenance")
    if not latest or latest < exp:
        return False, f"الإصدار الأحدث المعلن ({inf.get('latest')}) أقدم من {EXPECTED_APP_VERSION}"
    if (mn and mn >= exp) or mt is True:
        return True, ("الحد الأدنى المدعوم " + str(inf.get("min_supported")) if (mn and mn >= exp)
                      else "وضع الصيانة مفعّل (لا مستخدمين على إصدارات قديمة)")
    return False, (f"الحد الأدنى المدعوم ({inf.get('min_supported')}) أقل من {EXPECTED_APP_VERSION} "
                   "والصيانة غير مفعّلة: ما زال بإمكان إصدارات قديمة الاتصال")


def norm_index(ix):
    fields = tuple(
        (f.get("fieldPath"), f.get("order") or f.get("arrayConfig") or "")
        for f in ix.get("fields", [])
        if f.get("fieldPath") != "__name__"
    )
    return (ix.get("collectionGroup"), ix.get("queryScope"), fields)


# ------------------------------------------------------------------ الفحص المسبق
class Check:
    def __init__(self):
        self.items = []  # (level, name, detail)

    def add(self, level, name, detail=""):
        self.items.append((level, name, detail))
        {"ok": ok, "warn": warn, "err": bad}[level](name + (f" - {detail}" if detail else ""))

    @property
    def errors(self):
        return [i for i in self.items if i[0] == "err"]

    @property
    def warnings(self):
        return [i for i in self.items if i[0] == "warn"]


def chk_worker_undefined(chk):
    """فحص متغيرات غير معرّفة/مستعملة قبل تعريفها في ملفات الـ Worker (ESLint).
    يُتخطّى بهدوء إن لم يتوفر eslint 9+ أو node. لا يغيّر شيئاً في المشروع."""
    import tempfile
    src = os.path.join(WORKER_DIR, "src")
    if not (have("node") and os.path.isdir(src)):
        return
    local = os.path.join(WORKER_DIR, "node_modules", ".bin", "eslint")
    exe = local if os.path.exists(local) else ("eslint" if have("eslint") else "")
    if not exe:
        chk.add("warn", "تخطّي فحص ESLint للمتغيرات غير المعرّفة", "eslint غير مثبّت (اختياري: npm i -g eslint)")
        return
    rc, out = run_cmd(f'"{exe}" --version', timeout=60)
    m = re.search(r"v?(\d+)\.", out or "")
    if rc != 0 or not m or int(m.group(1)) < 9:
        chk.add("warn", "تخطّي فحص ESLint", "يلزم eslint 9 أو أحدث")
        return
    names = ("Response Request fetch crypto URL TextEncoder TextDecoder btoa atob console setTimeout "
             "clearTimeout setInterval clearInterval Headers URLSearchParams AbortController AbortSignal "
             "Uint8Array structuredClone caches WebSocket WebSocketPair ReadableStream Blob FormData "
             "queueMicrotask process Buffer").split()
    glob = ",".join(f'"{n}":"readonly"' for n in names)
    cfg = ('export default [{ignores:["**/*.test.js"]},{files:["**/*.js"],languageOptions:{ecmaVersion:2022,sourceType:"module",'
           'globals:{' + glob + '}},rules:{"no-undef":"error",'
           '"no-use-before-define":["error",{functions:false,variables:true,classes:true}]}}];')
    with tempfile.TemporaryDirectory() as td:
        cp = os.path.join(td, "eslint.config.mjs")
        with open(cp, "w", encoding="utf-8") as f:
            f.write(cfg)
        rc, out = run_cmd(f'"{exe}" -c "{cp}" --no-warn-ignored src', cwd=WORKER_DIR, timeout=300)
    if rc not in (0, 1):
        chk.add("warn", "تخطّي فحص ESLint (فشل تشغيل الأداة نفسها)", "\n" + tail(out, 6))
    elif rc == 0:
        chk.add("ok", "فحص ESLint: لا متغيرات غير معرّفة في src")
    else:
        chk.add("err", "ESLint وجد متغيرات غير معرّفة أو مستعملة قبل تعريفها", "\n" + tail(out, 15))


def preflight(chk):
    global STATUS_URL, STATUS_INFO, SUPPORT_EMAIL
    head("المرحلة 1: الفحص الشامل (قراءة فقط - لا شيء يُنشر)")

    # --- بايثون والمشروع
    ok_py = sys.version_info >= (3, 8)
    chk.add("ok" if ok_py else "err", f"Python {sys.version.split()[0]}", "" if ok_py else "يلزم 3.8 أو أحدث")
    required = ["pubspec.yaml", "firebase.json", "firestore.rules", "firestore.indexes.json",
                "agora_token_worker/wrangler.toml", "agora_token_worker/package.json",
                "tool/check_version_consistency.dart", "tool/backfill_users_v9.mjs"]
    missing = [p for p in required if not os.path.exists(os.path.join(ROOT, *p.split("/")))]
    if missing:
        chk.add("err", "ملفات المشروع", "مفقودة: " + ", ".join(missing))
    else:
        chk.add("ok", "ملفات المشروع الأساسية", ROOT)
    if missing and "pubspec.yaml" in missing:
        return  # لا فائدة من المتابعة خارج جذر المشروع

    # --- الأدوات
    tools = ["flutter", "dart", "node", "npm", "npx", "firebase"]
    miss_t = [t for t in tools if not have(t)]
    for t in tools:
        if t in miss_t:
            continue
        rc, out = run_cmd(f"{t} --version", timeout=90)
        v = (out.strip().splitlines() or [""])[0][:60] if rc == 0 else "لا يستجيب"
        chk.add("ok" if rc == 0 else "err", f"أداة {t}", v)
    if miss_t:
        chk.add("err", "أدوات مفقودة", ", ".join(miss_t))

    # --- تسجيلات الدخول
    if have("firebase"):
        rc, out = run_cmd("firebase login:list --non-interactive", cwd=ROOT, timeout=120)
        if rc != 0 or "no authorized accounts" in out.lower() or "not logged in" in out.lower():
            chk.add("err", "Firebase CLI غير مسجّل", "نفّذ: firebase login")
        else:
            m = re.search(r"[\w.+-]+@[\w.-]+", out)
            chk.add("ok", "Firebase CLI مسجّل", m.group(0) if m else "")
        rc, out = run_cmd("firebase projects:list --non-interactive", cwd=ROOT, timeout=120)
        listed = rc == 0 or "project(s) total" in out
        if listed and PROJECT_ID in out:
            chk.add("ok", f"حساب Firebase يرى المشروع {PROJECT_ID}")
        elif listed:
            chk.add("err", f"المشروع {PROJECT_ID} غير ظاهر لحساب Firebase المسجّل", "سجّل بحساب مشروع اللعبة")
        else:
            chk.add("warn", "تعذّر سرد مشاريع Firebase", "لم يُتحقق من صلاحية الوصول للمشروع")
    rc_rc = read(os.path.join(ROOT, ".firebaserc"))
    if rc_rc:
        m = re.search(r'"default"\s*:\s*"([^"]+)"', rc_rc)
        if m and m.group(1) != PROJECT_ID:
            chk.add("err", ".firebaserc", f"المشروع الافتراضي {m.group(1)} لا يطابق {PROJECT_ID}")
        else:
            chk.add("ok", ".firebaserc يطابق المشروع")
    if have("npx") and os.path.isdir(WORKER_DIR):
        rc, out = run_cmd("npx wrangler whoami", cwd=WORKER_DIR, timeout=180)
        low = out.lower()
        if rc != 0 or "not authenticated" in low or "not logged in" in low:
            chk.add("err", "Cloudflare (wrangler) غير مسجّل", "نفّذ: npx wrangler login")
        else:
            chk.add("ok", "Cloudflare (wrangler) مسجّل")

    # --- الإصدارات
    pub = read(os.path.join(ROOT, "pubspec.yaml"))
    m = re.search(r"^version:\s*([0-9.]+)\+?(\d*)", pub, re.M)
    if m:
        okv = m.group(1) == EXPECTED_APP_VERSION and (not EXPECTED_BUILD or m.group(2) == EXPECTED_BUILD)
        chk.add("ok" if okv else "err", f"pubspec version = {m.group(1)}+{m.group(2)}",
                "" if okv else f"المتوقع {EXPECTED_APP_VERSION}+{EXPECTED_BUILD}")
    else:
        chk.add("err", "pubspec.yaml", "لا يوجد سطر version")
    if have("dart"):
        rc, out = run_cmd("dart run tool/check_version_consistency.dart", cwd=ROOT, timeout=600)
        if rc == 0:
            chk.add("ok", "اتساق الإصدارات (check_version_consistency)")
        else:
            chk.add("err", "اتساق الإصدارات فشل", "\n" + tail(out, 12))

    # --- الاختبارات
    if have("flutter"):
        rc, out = run_cmd("flutter pub get", cwd=ROOT, timeout=900)
        chk.add("ok" if rc == 0 else "err", "flutter pub get", "" if rc == 0 else "\n" + tail(out, 12))
        if not ARGS.skip_tests:
            t0 = time.time()
            say(col(C.DIM, "         (يجري flutter analyze و flutter test، قد يستغرق عدة دقائق...)"))
            rc, out = run_cmd("flutter analyze --no-fatal-infos", cwd=ROOT, timeout=1800)
            if rc == 0:
                chk.add("ok", "flutter analyze نظيف")
            elif re.search(r"^\s*error\b", out, re.M | re.I):
                chk.add("err", "flutter analyze وجد أخطاء", "\n" + tail(out, 12))
            else:
                chk.add("warn", "flutter analyze أبلغ عن ملاحظات (بلا أخطاء)", "\n" + tail(out, 6))
            rc, out = run_cmd("flutter test", cwd=ROOT, timeout=3600)
            m2 = re.findall(r"\+(\d+)", out)
            n = f"{m2[-1]} اختبار، " if m2 else ""
            chk.add("ok" if rc == 0 else "err", f"flutter test ({n}{int(time.time() - t0)} ث)",
                    "" if rc == 0 else "\n" + tail(out, 15))
        else:
            chk.add("warn", "تخطّي اختبارات Flutter (--skip-tests)")
    if os.path.isdir(WORKER_DIR) and have("npm"):
        if not os.path.isdir(os.path.join(WORKER_DIR, "node_modules")):
            chk.add("warn", "agora_token_worker/node_modules غير موجود", "سيُنفَّذ npm install محلياً أول الخطة")
        else:
            rc, out = run_cmd("npm test", cwd=WORKER_DIR, timeout=900)
            chk.add("ok" if rc == 0 else "err", "اختبارات الـ Worker (npm test)",
                    "" if rc == 0 else "\n" + tail(out, 15))
        chk_worker_undefined(chk)

    # --- الأسرار
    if os.path.isdir(WORKER_DIR) and have("npx"):
        rc, out = run_cmd("npx wrangler secret list --config wrangler.toml", cwd=WORKER_DIR, timeout=180)
        present = set()
        if rc == 0:
            try:
                present = {i.get("name", "") for i in json.loads(out[out.index("["):])}
            except ValueError:
                present = set(re.findall(r'"?name"?\s*[:=]\s*"?([A-Z][A-Z0-9_]+)', out))
            want = [w for w in expected_secrets() if w not in toml_plain_vars()]
            miss = [w for w in want if w not in present]
            chk.add("ok", f"أسرار الـ Worker الموجودة: {len(present)}", ", ".join(sorted(present)))
            if miss:
                chk.add("warn", "أسرار يذكرها الكود وغير موجودة", ", ".join(miss) +
                        "  (السكربت لا يضبط أسراراً؛ اضبطها بنفسك إن كانت مطلوبة: npx wrangler secret put NAME)")
            elif want:
                chk.add("ok", "كل الأسرار التي يطلبها الكود موجودة")
        else:
            chk.add("warn", "تعذّر عرض أسرار wrangler", "\n" + tail(out, 5))

    # --- الحالة الحية
    STATUS_URL = ARGS.status_url or os.environ.get("GAMEPLAN_STATUS_URL")
    if not STATUS_URL:
        nm = worker_name()
        say(col(C.DIM, f"         رابط الـ Worker لقراءة الحالة (اسمه في wrangler.toml: {nm}). "
                       "مثال: https://xxx.yyy.workers.dev"))
        try:
            STATUS_URL = input("  أدخل رابط الـ Worker (أو Enter للتخطي): ").strip() or None
        except EOFError:
            STATUS_URL = None
    STATUS_INFO, err = fetch_status()
    if STATUS_INFO:
        chk.add("ok", "الحالة الحية /v1/app/status",
                f"LATEST={STATUS_INFO['latest']}  MIN_SUPPORTED={STATUS_INFO['min_supported']}  "
                f"الصيانة={STATUS_INFO['maintenance']}")
    else:
        chk.add("warn", "الحالة الحية غير متوفرة", (err or "") + " - القواعد والترحيل سيُؤجَّلان")

    # --- الفهارس
    try:
        local = json.loads(read(INDEXES_FILE) or "{}").get("indexes", [])
    except ValueError:
        local = []
        chk.add("err", "firestore.indexes.json غير صالح")
    if have("firebase"):
        rc, out = run_cmd(f"firebase firestore:indexes --project {PROJECT_ID} --non-interactive", cwd=ROOT, timeout=180)
        if rc == 0:
            try:
                remote = json.loads(out[out.index("{"):]).get("indexes", [])
                rk = {norm_index(i) for i in remote}
                lk = [norm_index(i) for i in local]
                new = [k for k in lk if k not in rk]
                extra = [k for k in rk if k not in set(lk)]
                chk.add("ok", f"الفهارس: {len(local)} محلية، {len(remote)} حية، {len(new)} جديدة ستُنشأ")
                for k in new:
                    info("جديد: " + f"{k[0]} ({k[1]}): " + ", ".join(f"{a} {b}" for a, b in k[2]))
                if extra:
                    chk.add("warn", f"{len(extra)} فهرس حي غير موجود في الملف المحلي",
                            "لن يُحذف شيء تلقائياً (النشر بلا --force)")
            except ValueError:
                chk.add("warn", "تعذّر تفسير فهارس Firestore الحية")
        else:
            chk.add("warn", "تعذّر قراءة فهارس Firestore الحية", "\n" + tail(out, 4))

    # --- hosting
    fj = read(os.path.join(ROOT, "firebase.json"))
    m = re.search(r'"public"\s*:\s*"([^"]+)"', fj)
    if not m or m.group(1) != "firebase_public":
        chk.add("err", "firebase.json hosting.public", f"المتوقع firebase_public، الموجود {m.group(1) if m else 'لا شيء'}")
    else:
        chk.add("ok", "firebase.json ينشر من firebase_public")
    if os.path.isdir(HOSTING_SRC):
        files = rel_files(HOSTING_SRC)
        chk.add("ok", f"hosting_pages موجود ({len(files)} ملف) وسيُبنى منه firebase_public")
        text_all = "".join(read(os.path.join(HOSTING_SRC, f)) for f in files if f.lower().endswith(TEXT_EXT))
        if re.search(r"90\s*(يوم|days)", text_all):
            chk.add("warn", "صفحات hosting تذكر مدة 90 يوماً", "راجع النص (نسخ احتياطية محذوفة سابقاً)")
        if PLACEHOLDER in text_all and not ARGS.gated_only:
            SUPPORT_EMAIL = ARGS.support_email
            if not SUPPORT_EMAIL:
                try:
                    SUPPORT_EMAIL = input(f"  صفحات hosting تحوي {PLACEHOLDER}. أدخل بريد الدعم الحقيقي: ").strip()
                except EOFError:
                    SUPPORT_EMAIL = ""
            if SUPPORT_EMAIL and re.match(r"^[^@\s]+@[^@\s]+\.[^@\s]+$", SUPPORT_EMAIL):
                chk.add("ok", "بريد الدعم لصفحات hosting", SUPPORT_EMAIL)
            else:
                SUPPORT_EMAIL = None
                chk.add("err", "بريد الدعم مفقود أو غير صالح", "مرّر --support-email أو أدخله عند السؤال")
        else:
            chk.add("ok", "لا عنصر نائب للبريد في صفحات hosting")
        if os.path.isdir(FIREBASE_PUBLIC):
            ex = rel_files(FIREBASE_PUBLIC) - files
            if ex:
                chk.add("warn", f"{len(ex)} ملف في firebase_public الحالي ليس من القوالب",
                        "لن يدخل النسخة الجديدة؛ يُحفظ القديم في firebase_public.bak")
    elif os.path.isdir(FIREBASE_PUBLIC):
        chk.add("warn", "hosting_pages غير موجود", "سيُنشر firebase_public كما هو (قد يكون أقدم)")
    else:
        chk.add("err", "لا hosting_pages ولا firebase_public")

    # --- ترحيل المستخدمين: تجربة جافة (لا تكتب)
    if have("node") and os.path.exists(os.path.join(ROOT, "tool", "backfill_users_v9.mjs")):
        rc, out = run_cmd(f"node tool/backfill_users_v9.mjs --project {PROJECT_ID}", cwd=ROOT, timeout=900)
        PRE["backfill_out"] = out
        parsed_report = None
        if "{" in out and "}" in out:
            try:
                parsed_report = json.loads(out[out.index("{"):out.rindex("}") + 1])
            except ValueError:
                parsed_report = None
        if rc != 0:
            PRE["backfill_reason"] = "فشلت التجربة الجافة"
            chk.add("warn", "ترحيل المستخدمين: التجربة الجافة فشلت (الترحيل سيُؤجَّل)", "\n" + tail(out, 8))
        elif isinstance(parsed_report, dict):
            h = parsed_report.get("handles") or {}
            p = parsed_report.get("private") or {}
            issues = []
            if h.get("conflicts"):
                issues.append(f"handles.conflicts={len(h['conflicts'])}")
            if h.get("failed"):
                issues.append(f"handles.failed={len(h['failed'])}")
            if p.get("failed"):
                issues.append(f"private.failed={len(p['failed'])}")
            if issues:
                PRE["backfill_reason"] = "التجربة الجافة أظهرت تعارضات/أخطاء"
                chk.add("warn", "ترحيل المستخدمين: تعارضات في التجربة الجافة (الترحيل سيُؤجَّل)", ", ".join(issues))
            else:
                PRE["backfill_ok"], PRE["backfill_reason"] = True, ""
                chk.add("ok", "ترحيل المستخدمين: التجربة الجافة نظيفة (بلا تعارضات)")
                info("آخر سطور مخرجاتها:")
                say(tail(out, 6))
        else:
            bad_lines = [l for l in out.splitlines()
                         if re.search(r"conflict|collision|duplicate|error|fail|تعارض", l, re.I)
                         and not re.search(r":\s*\[\s*\]|\b0\b|none|no (conflict|error)", l, re.I)]
            if bad_lines:
                PRE["backfill_reason"] = "التجربة الجافة أظهرت تعارضات/أخطاء"
                chk.add("warn", "ترحيل المستخدمين: تعارضات في التجربة الجافة (الترحيل سيُؤجَّل)",
                        "\n" + "\n".join("         | " + l for l in bad_lines[:8]))
            else:
                PRE["backfill_ok"], PRE["backfill_reason"] = True, ""
                chk.add("ok", "ترحيل المستخدمين: التجربة الجافة نظيفة (بلا تعارضات)")
                info("آخر سطور مخرجاتها:")
                say(tail(out, 6))


def rel_files(folder):
    out = set()
    for base, _d, files in os.walk(folder):
        for f in files:
            out.add(os.path.relpath(os.path.join(base, f), folder))
    return out


# ------------------------------------------------------------------ الخطة
def build_plan():
    npm_needed = os.path.isdir(WORKER_DIR) and not os.path.isdir(os.path.join(WORKER_DIR, "node_modules"))
    P = PROJECT_ID
    steps = []

    def add(key, title, cmds, fn, gated=False, note=""):
        steps.append({"key": key, "title": title, "cmds": cmds, "fn": fn, "gated": gated, "note": note})
    if not ARGS.gated_only:
        if npm_needed:
            add("npm", "تثبيت اعتماديات الـ Worker (محلي)", ["npm install  (agora_token_worker)"], st_npm)
        add("worker", "نشر الـ Worker على Cloudflare", ["npx wrangler deploy --config wrangler.toml  (agora_token_worker)"], st_worker)
        add("indexes", "نشر فهارس Firestore (آمنة للإصدارات القديمة)",
            [f"firebase deploy --only firestore:indexes --project {P} --non-interactive"], st_indexes)
        hc = ["بناء firebase_public من hosting_pages" + (" مع بريد الدعم" if SUPPORT_EMAIL else "") + " (القديم يُحفظ .bak)",
              f"firebase deploy --only hosting --project {P} --non-interactive"]
        add("hosting", "نشر صفحات hosting (privacy / delete-account)", hc, st_hosting)
    add("rules", "نشر قواعد Firestore  [مشروطة ببوابة الأمان]",
        [f"firebase deploy --only firestore:rules --project {P} --non-interactive"], st_rules, gated=True)
    add("backfill", "ترحيل المستخدمين v9 --apply  [مشروط ببوابة الأمان]",
        [f"node tool/backfill_users_v9.mjs --project {P} --apply"], st_backfill, gated=True)
    for s in steps:
        for c in s["cmds"]:
            low = c.lower()
            bad_w = [w for w in FORBIDDEN if w in low]
            if bad_w:
                raise SystemExit(f"فحص ذاتي: أمر ممنوع في الخطة ({bad_w}): {c}")
    return steps


def show_plan(steps, chk):
    head("المرحلة 2: ملخص الخطة")
    gate_ok, gate_reason = gate_state(STATUS_INFO)
    for i, s in enumerate(steps, 1):
        say(col(C.B, f"  {i}. {s['title']}"))
        for c in s["cmds"]:
            info("$ " + c)
    say("")
    say(col(C.B, "  بوابة الأمان للقواعد والترحيل (تُعاد قراءتها حياً بعد نشر الـ Worker):"))
    if gate_ok:
        ok("مفتوحة حالياً: " + gate_reason)
    else:
        warn("مغلقة حالياً: " + gate_reason)
        info("إن بقيت مغلقة وقت التنفيذ تُؤجَّل الخطوتان 'القواعد' و'الترحيل' (ليس فشلاً)، وتُنفَّذ بقية الخطة.")
        info("للتنفيذ لاحقاً بعد نشر الإصدار ورفع الحد الأدنى: python tool/deploy_v12.py --gated-only")
    if not PRE["backfill_ok"]:
        warn("الترحيل (--apply) مؤجَّل: " + PRE["backfill_reason"])
    info("الترحيل --apply لا يُنفَّذ إلا إذا نُشرت القواعد في هذا التشغيل والتجربة الجافة نظيفة.")
    say("")
    say(col(C.B, "  ثوابت: لا بناء APK، لا لمس التوقيع/keystore/SHA/google-services.json، لا تغيير للصيانة، لا ضبط أسرار."))
    head("ملخص نتائج الفحص")
    say(f"  نجاح: {len([i for i in chk.items if i[0] == 'ok'])}   "
        f"تحذيرات: {len(chk.warnings)}   أخطاء: {len(chk.errors)}")
    for lvl, n, d in chk.errors:
        bad(n + (f" - {d}" if d else ""))
    for lvl, n, d in chk.warnings:
        warn(n + (f" - {d}" if d else ""))


# ------------------------------------------------------------------ الخطوات
class StepFail(Exception):
    pass


class StepDeferred(Exception):
    pass


def must(cmd, cwd=None, timeout=None):
    rc, out = run_cmd(cmd, cwd=cwd, live=True, timeout=timeout)
    if rc != 0:
        raise StepFail(f"فشل الأمر (كود {rc}): {cmd}")
    return out


def st_npm():
    must("npm install", cwd=WORKER_DIR, timeout=1200)


def st_worker():
    must("npx wrangler deploy --config wrangler.toml", cwd=WORKER_DIR, timeout=900)


def st_indexes():
    must(f"firebase deploy --only firestore:indexes --project {PROJECT_ID} --non-interactive", cwd=ROOT, timeout=900)
    info(f"تابع اكتمال بناء الفهارس: https://console.firebase.google.com/project/{PROJECT_ID}/firestore/indexes")


def st_hosting():
    if os.path.isdir(HOSTING_SRC):
        new_dir = FIREBASE_PUBLIC + ".new"
        if os.path.isdir(new_dir):
            shutil.rmtree(new_dir)  # مجلد مؤقت أنشأه هذا السكربت نفسه
        for base, _d, files in os.walk(HOSTING_SRC):
            rel = os.path.relpath(base, HOSTING_SRC)
            tgt = os.path.join(new_dir, "" if rel == "." else rel)
            os.makedirs(tgt, exist_ok=True)
            for f in files:
                src = os.path.join(base, f)
                with open(src, "rb") as fh:
                    data = fh.read()
                if SUPPORT_EMAIL and f.lower().endswith(TEXT_EXT):
                    try:
                        data = data.decode("utf-8").replace(PLACEHOLDER, SUPPORT_EMAIL).encode("utf-8")
                    except UnicodeDecodeError:
                        pass
                with open(os.path.join(tgt, f), "wb") as fh:
                    fh.write(data)
        if os.path.isdir(FIREBASE_PUBLIC):
            backup = FIREBASE_PUBLIC + ".bak"
            if os.path.isdir(backup):
                shutil.move(backup, backup + "." + datetime.datetime.now().strftime("%Y%m%d%H%M%S"))
            shutil.move(FIREBASE_PUBLIC, backup)
            info("حُفظ firebase_public القديم في firebase_public.bak")
        shutil.move(new_dir, FIREBASE_PUBLIC)
        left = [f for f in rel_files(FIREBASE_PUBLIC)
                if f.lower().endswith(TEXT_EXT) and PLACEHOLDER in read(os.path.join(FIREBASE_PUBLIC, f))]
        if left:
            raise StepFail("ما زال العنصر النائب للبريد موجوداً في: " + ", ".join(left))
        info("بُني firebase_public من hosting_pages")
    must(f"firebase deploy --only hosting --project {PROJECT_ID} --non-interactive", cwd=ROOT, timeout=900)


RULES_DEPLOYED = {"v": False}


def st_rules():
    global STATUS_INFO
    inf, err = fetch_status()
    if inf:
        STATUS_INFO = inf
    allowed, reason = gate_state(STATUS_INFO)
    say("  إعادة قراءة الحالة الحية بعد نشر الـ Worker: " +
        (f"LATEST={STATUS_INFO['latest']} MIN={STATUS_INFO['min_supported']} صيانة={STATUS_INFO['maintenance']}"
         if STATUS_INFO else (err or "غير متوفرة")))
    if not allowed:
        raise StepDeferred("البوابة مغلقة: " + reason)
    info("البوابة مفتوحة: " + reason)
    must(f"firebase deploy --only firestore:rules --project {PROJECT_ID} --non-interactive", cwd=ROOT, timeout=900)
    RULES_DEPLOYED["v"] = True


def st_backfill():
    if not RULES_DEPLOYED["v"]:
        raise StepDeferred("القواعد لم تُنشر في هذا التشغيل")
    if not PRE["backfill_ok"]:
        raise StepDeferred(PRE["backfill_reason"] + " - راجع التجربة الجافة وشغّل الترحيل يدوياً")
    must(f"node tool/backfill_users_v9.mjs --project {PROJECT_ID} --apply", cwd=ROOT, timeout=3600)


# ------------------------------------------------------------------ التنفيذ والتقرير
def execute(steps):
    head("المرحلة 4: التنفيذ")
    results = []
    failed = False
    for i, s in enumerate(steps, 1):
        if failed:
            results.append((s["title"], "skipped", "لم يُنفَّذ بسبب فشل سابق", 0))
            continue
        say("")
        say(col(C.B + C.CYN, f"--- [{i}/{len(steps)}] {s['title']}"))
        t0 = time.time()
        try:
            s["fn"]()
            results.append((s["title"], "ok", "", time.time() - t0))
            ok("تمّت")
        except StepDeferred as e:
            results.append((s["title"], "deferred", str(e), time.time() - t0))
            warn("مؤجَّلة: " + str(e))
        except StepFail as e:
            failed = True
            results.append((s["title"], "failed", str(e), time.time() - t0))
            bad(str(e))
            say(col(C.RED, "  توقّف التنفيذ عند أول فشل. لم تُنفَّذ الخطوات اللاحقة. أصلح السبب ثم أعد التشغيل."))
        except Exception as e:  # خطأ غير متوقع (ملفات مثلاً)
            failed = True
            results.append((s["title"], "failed", f"{type(e).__name__}: {e}", time.time() - t0))
            bad(f"{type(e).__name__}: {e}")
    return results


def final_report(results):
    head("التقرير النهائي")
    mark = {"ok": col(C.GRN, "تم     "), "failed": col(C.RED, "فشل    "),
            "skipped": col(C.YEL, "تخطّي  "), "deferred": col(C.YEL, "مؤجَّل ")}
    for t, st, d, secs in results:
        say(f"  {mark[st]} {t}" + (f"  ({int(secs)} ث)" if secs else "") + (f"\n           {d}" if d else ""))
    deferred = [r for r in results if r[1] == "deferred"]
    if deferred:
        say("")
        say(col(C.B, "  ما بقي عليك:"))
        info("بعد أن ينتشر الإصدار 1.0.6+8 ويُرفع MIN_SUPPORTED (أو تكون الصيانة مفعّلة) شغّل:")
        info("python tool/deploy_v12.py --gated-only")
    say("")
    say("  تذكير: بناء APK والتوقيع/SHA خطوتك أنت. هذا السكربت لم يقترب منها.")
    if any(r[1] == "failed" for r in results):
        return 1
    return 2 if deferred else 0


def save_log():
    try:
        os.makedirs(LOG_DIR, exist_ok=True)
        p = os.path.join(LOG_DIR, "deploy_v12_" + datetime.datetime.now().strftime("%Y%m%d-%H%M%S") + ".txt")
        with open(p, "w", encoding="utf-8") as f:
            f.write("\n".join(LOG))
        print(f"\n  سجل كامل محفوظ في: {p}")
    except OSError as e:
        print(f"  تعذّر حفظ السجل: {e}")


def main():
    global ARGS, DRY
    ap = argparse.ArgumentParser(description="نشر Game Planet v12 بضغطة واحدة (بدون APK وبدون توقيع)")
    ap.add_argument("--dry-run", action="store_true")
    ap.add_argument("--check", action="store_true")
    ap.add_argument("--gated-only", action="store_true")
    ap.add_argument("--skip-tests", action="store_true")
    ap.add_argument("--status-url")
    ap.add_argument("--support-email")
    ap.add_argument("--no-color", action="store_true")
    ARGS = ap.parse_args()
    DRY = ARGS.dry_run
    setup_console()
    say(col(C.B, "Game Planet v12 - نشر بضغطة واحدة") + f"   [{datetime.datetime.now():%Y-%m-%d %H:%M}]")
    say(f"جذر المشروع: {ROOT}")
    if DRY:
        say(col(C.YEL, "وضع --dry-run: لا أوامر ولا اتصال ولا كتابة ملفات. هذه هي الخطة فقط."))
        steps = build_plan()
        head("الخطة")
        for i, s in enumerate(steps, 1):
            say(col(C.B, f"  {i}. {s['title']}"))
            for c in s["cmds"]:
                info("$ " + c)
        return 0
    chk = Check()
    try:
        preflight(chk)
        steps = build_plan()
        show_plan(steps, chk)
        if chk.errors:
            say("")
            bad("توجد أخطاء تمنع التنفيذ. أصلحها ثم أعد تشغيل السكربت. لم يُنفَّذ شيء.")
            return 1
        if ARGS.check:
            say("\n  (--check) انتهى الفحص دون تنفيذ.")
            return 0
        head("المرحلة 3: التأكيد")
        try:
            ans = input("هل تريد تنفيذ الأوامر أعلاه الآن؟\nاكتب 1 ثم Enter للتنفيذ، أو أي شيء آخر للإلغاء: ").strip()
        except EOFError:
            ans = ""
        if ans != "1":
            say("  أُلغي التنفيذ. لم يُغيَّر شيء.")
            return 1
        results = execute(steps)
        code = final_report(results)
        save_log()
        return code
    except KeyboardInterrupt:
        say("\n  أوقفه المستخدم (Ctrl+C).")
        return 1


if __name__ == "__main__":
    rc = 1
    try:
        rc = main()
    finally:
        pause_if_own_window()
    sys.exit(rc)
