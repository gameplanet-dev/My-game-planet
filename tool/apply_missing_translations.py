#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""يضيف الترجمات الناقصة (53 نصاً) إلى قواميس en/fr/es.

الترجمات محرَّرة يدوياً مع مراعاة:
  - سياق كل نص (رسالة/عنوان/زر/تلميح) في الكود.
  - البدائل {name} {room} {count} {message} {status} تبقى كما هي بلا ترجمة.
  - المصطلحات الموحّدة مع القواميس الموجودة (room=salle, bot=bot, admin=administrateur...).
  - قواعد الترقيم: الفرنسية بمسافة قبل ! ? : · الإنجليزية/الإسبانية بلا مسافة.
  - النبرة: مخاطبة مباشرة بنفس أسلوب النصوص الحالية.

الاستخدام: python3 tool/apply_missing_translations.py
"""
import io
import json
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
STRINGS = os.path.join(ROOT, 'lib', 'src', 'core', 'l10n', 'strings')

# ─────────────────────────────────────────────────────────────
#  الترجمات — المفتاح هو النص العربي كما يظهر في الكود حرفياً.
# ─────────────────────────────────────────────────────────────
TRANSLATIONS = {
    # ── الغرف: البوتات والحضور ───────────────────────────────
    'تم طرد البوت من الغرفة.': {
        'en': 'The bot was removed from the room.',
        'fr': 'Le bot a été expulsé de la salle.',
        'es': 'El bot fue expulsado de la sala.',
    },
    'تم حظر البوت من هذه الغرفة.': {
        'en': 'The bot was blocked from this room.',
        'fr': 'Le bot a été bloqué de cette salle.',
        'es': 'El bot fue bloqueado de esta sala.',
    },
    'تم فك حظر البوت من هذه الغرفة.': {
        'en': 'The bot was unblocked from this room.',
        'fr': 'Le bot a été débloqué de cette salle.',
        'es': 'El bot fue desbloqueado de esta sala.',
    },
    'هذا البوت محظور من الغرفة.': {
        'en': 'This bot is blocked from the room.',
        'fr': 'Ce bot est bloqué de la salle.',
        'es': 'Este bot está bloqueado de la sala.',
    },
    'فقط المالك يمكنه طرد البوت.': {
        'en': 'Only the owner can remove the bot.',
        'fr': 'Seul le propriétaire peut expulser le bot.',
        'es': 'Solo el propietario puede expulsar al bot.',
    },
    'فقط مالك الغرفة يمكنه إضافة بوت.': {
        'en': 'Only the room owner can add a bot.',
        'fr': 'Seul le propriétaire de la salle peut ajouter un bot.',
        'es': 'Solo el propietario de la sala puede añadir un bot.',
    },
    'تمت إضافة بوت إلى الغرفة.': {
        'en': 'A bot was added to the room.',
        'fr': 'Un bot a été ajouté à la salle.',
        'es': 'Se añadió un bot a la sala.',
    },
    'الغرفة مكتملة بالفعل.': {
        'en': 'The room is already full.',
        'fr': 'La salle est déjà complète.',
        'es': 'La sala ya está completa.',
    },
    'خرجت من الغرفة {room}.': {
        'en': 'You left the room {room}.',
        'fr': 'Vous avez quitté la salle {room}.',
        'es': 'Saliste de la sala {room}.',
    },
    'إنشاء غرفة {name}': {
        'en': 'Create room {name}',
        'fr': 'Créer la salle {name}',
        'es': 'Crear sala {name}',
    },
    'تم طردك من الغرفة.': {
        'en': 'You were removed from the room.',
        'fr': 'Vous avez été expulsé de la salle.',
        'es': 'Fuiste expulsado de la sala.',
    },
    'تم حظرك من الغرفة.': {
        'en': 'You were blocked from the room.',
        'fr': 'Vous avez été bloqué de la salle.',
        'es': 'Fuiste bloqueado de la sala.',
    },
    'تم استبعادك من الغرفة بسبب عدم النشاط أو فقدان الاتصال.': {
        'en': 'You were removed from the room due to inactivity or lost connection.',
        'fr': 'Vous avez été retiré de la salle pour inactivité ou perte de connexion.',
        'es': 'Fuiste retirado de la sala por inactividad o pérdida de conexión.',
    },
    'تنبيه: أنت في وضع الصمت أو خارج المحادثة الصوتية منذ 4 دقائق. سيتم إخراجك وإغلاق الغرفة بعد دقيقة واحدة إذا استمر الصمت.': {
        'en': 'Notice: you have been muted or out of the voice chat for 4 minutes. You will be removed and the room closed in one minute if you remain silent.',
        'fr': 'Attention : vous êtes en sourdine ou hors du chat vocal depuis 4 minutes. Vous serez retiré et la salle fermée dans une minute si vous restez silencieux.',
        'es': 'Aviso: llevas 4 minutos en silencio o fuera del chat de voz. Serás retirado y se cerrará la sala en un minuto si sigues en silencio.',
    },
    'تم استبعادك وإغلاق الغرفة بسبب عدم النشاط والتزام الصمت لمدة 5 دقائق.': {
        'en': 'You were removed and the room closed due to inactivity and five minutes of silence.',
        'fr': "Vous avez été retiré et la salle fermée pour inactivité et cinq minutes de silence.",
        'es': 'Fuiste retirado y se cerró la sala por inactividad y cinco minutos de silencio.',
    },
    'غرفة خاصة. تم دق الباب، يرجى انتظار المالك ريثما يفتح لك الباب.': {
        'en': 'Private room. You knocked; please wait for the owner to let you in.',
        'fr': "Salle privée. Vous avez frappé ; veuillez attendre que le propriétaire vous ouvre.",
        'es': 'Sala privada. Has llamado; espera a que el propietario te abra.',
    },
    'انتهت مهلة دق الباب (دقيقتان) دون رد من المالك.': {
        'en': 'The knock timed out (two minutes) with no response from the owner.',
        'fr': "La demande d'entrée a expiré (deux minutes) sans réponse du propriétaire.",
        'es': 'La solicitud de entrada expiró (dos minutos) sin respuesta del propietario.',
    },
    'طلب الانضمام (الاستئذان)': {
        'en': 'Join request (ask to enter)',
        'fr': "Demande d'adhésion (demander à entrer)",
        'es': 'Solicitud de ingreso (pedir permiso)',
    },
    'طلبات الانضمام المعلقة ({count})': {
        'en': 'Pending join requests ({count})',
        'fr': "Demandes d'adhésion en attente ({count})",
        'es': 'Solicitudes de ingreso pendientes ({count})',
    },

    # ── الألعاب: حجر-ورقة-مقص ────────────────────────────────
    'فقط مالك الغرفة يمكنه بدء المباراة.': {
        'en': 'Only the room owner can start the match.',
        'fr': 'Seul le propriétaire de la salle peut lancer la partie.',
        'es': 'Solo el propietario de la sala puede iniciar la partida.',
    },
    'اللعبة ليست نشطة حالياً.': {
        'en': 'The game is not active right now.',
        'fr': "Le jeu n'est pas actif pour le moment.",
        'es': 'El juego no está activo en este momento.',
    },
    'أنت في وضع المتفرج.': {
        'en': 'You are in spectator mode.',
        'fr': 'Vous êtes en mode spectateur.',
        'es': 'Estás en modo espectador.',
    },
    'المنافس': {
        'en': 'Opponent',
        'fr': 'Adversaire',
        'es': 'Oponente',
    },
    '• مواجهة 1 ضد 1 حماسية وسريعة.\\n': {
        'en': '• A fast, exciting 1-on-1 showdown.\\n',
        'fr': '• Un duel 1 contre 1 rapide et palpitant.\\n',
        'es': '• Un duelo 1 contra 1 rápido y emocionante.\\n',
    },
    'تعذر بدء اللعبة، يرجى المحاولة مرة أخرى.': {
        'en': 'Could not start the game. Please try again.',
        'fr': 'Impossible de lancer le jeu. Veuillez réessayer.',
        'es': 'No se pudo iniciar el juego. Inténtalo de nuevo.',
    },

    # ── المصادقة ومركز الإدارة ───────────────────────────────
    'أُلغي تسجيل الدخول عبر Google.': {
        'en': 'Google sign-in was cancelled.',
        'fr': 'La connexion via Google a été annulée.',
        'es': 'Se canceló el inicio de sesión con Google.',
    },
    'هذا الجهاز غير مصرح له بالدخول إلى مركز الإدارة.': {
        'en': 'This device is not authorised to access the admin centre.',
        'fr': "Cet appareil n'est pas autorisé à accéder au centre d'administration.",
        'es': 'Este dispositivo no está autorizado para acceder al centro de administración.',
    },
    'هذا الحساب غير مصرح له بالدخول إلى مركز الإدارة.': {
        'en': 'This account is not authorised to access the admin centre.',
        'fr': "Ce compte n'est pas autorisé à accéder au centre d'administration.",
        'es': 'Esta cuenta no está autorizada para acceder al centro de administración.',
    },
    'تم التحقق من بصمة جهاز المدير بنجاح. جاري الدخول لمركز الإدارة.': {
        'en': 'Admin device fingerprint verified. Entering the admin centre.',
        'fr': "Empreinte de l'appareil administrateur vérifiée. Accès au centre d'administration.",
        'es': 'Huella del dispositivo administrador verificada. Accediendo al centro de administración.',
    },
    'دخول مركز الإدارة ببصمة الجهاز': {
        'en': 'Enter admin centre with device fingerprint',
        'fr': "Accéder au centre d'administration par empreinte de l'appareil",
        'es': 'Entrar al centro de administración con la huella del dispositivo',
    },
    'تم التحقق من حساب المشرف بنجاح. جاري الدخول لمركز الإدارة.': {
        'en': 'Administrator account verified. Entering the admin centre.',
        'fr': "Compte administrateur vérifié. Accès au centre d'administration.",
        'es': 'Cuenta de administrador verificada. Accediendo al centro de administración.',
    },
    'دخول المشرف إلى مركز الإدارة': {
        'en': 'Administrator sign-in to the admin centre',
        'fr': "Connexion de l'administrateur au centre d'administration",
        'es': 'Inicio de sesión del administrador en el centro de administración',
    },

    # ── شاشة الصيانة (للمشرف) ────────────────────────────────
    'يرجى كتابة رسالة الصيانة أولاً لإرسالها للاعبين.': {
        'en': 'Please write the maintenance message before sending it to players.',
        'fr': "Veuillez d'abord écrire le message de maintenance avant de l'envoyer aux joueurs.",
        'es': 'Escribe primero el mensaje de mantenimiento antes de enviarlo a los jugadores.',
    },
    'إرسال تنبيه الصيانة لجميع اللاعبين': {
        'en': 'Send a maintenance notice to all players',
        'fr': 'Envoyer un avis de maintenance à tous les joueurs',
        'es': 'Enviar un aviso de mantenimiento a todos los jugadores',
    },
    'هل تريد إرسال هذا التنبيه الآن لجميع المستخدمين (إشعار خارجي بالهاتف، وتنبيه فوري داخل التطبيق، ورسالة في الغرف) دون تفعيل وضع الصيانة؟\\n\\nنص التنبيه:\\n"{message}"': {
        'en': 'Send this notice now to all users (a phone push notification, an in-app alert, and a message in the rooms) without enabling maintenance mode?\\n\\nNotice text:\\n"{message}"',
        'fr': 'Envoyer maintenant cet avis à tous les utilisateurs (notification push sur le téléphone, alerte dans l\'application et message dans les salles) sans activer le mode maintenance ?\\n\\nTexte de l\'avis :\\n"{message}"',
        'es': '¿Enviar este aviso ahora a todos los usuarios (notificación push al teléfono, alerta dentro de la app y mensaje en las salas) sin activar el modo mantenimiento?\\n\\nTexto del aviso:\\n"{message}"',
    },
    'إرسال التنبيه الآن': {
        'en': 'Send the notice now',
        'fr': "Envoyer l'avis maintenant",
        'es': 'Enviar el aviso ahora',
    },
    'تم إرسال تنبيه الصيانة لجميع اللاعبين بنجاح 📢': {
        'en': 'The maintenance notice was sent to all players successfully 📢',
        'fr': 'L\'avis de maintenance a bien été envoyé à tous les joueurs 📢',
        'es': 'El aviso de mantenimiento se envió a todos los jugadores correctamente 📢',
    },
    'تأكيد تفعيل وضع الصيانة': {
        'en': 'Confirm enabling maintenance mode',
        'fr': 'Confirmer l\'activation du mode maintenance',
        'es': 'Confirmar la activación del modo mantenimiento',
    },
    'تحذير: تفعيل وضع الصيانة سيقوم فوراً بطرد جميع اللاعبين من التطبيق والغرف والمحادثات الصوتية ونقلهم لشاشة الصيانة، ولن يستطيع الدخول سوى المشرف. هل تريد الاستمرار؟': {
        'en': 'Warning: enabling maintenance mode will immediately remove all players from the app, the rooms and the voice chats, and move them to the maintenance screen. Only the administrator will be able to sign in. Do you want to continue?',
        'fr': "Attention : activer le mode maintenance retirera immédiatement tous les joueurs de l'application, des salles et des chats vocaux, et les redirigera vers l'écran de maintenance. Seul l'administrateur pourra se connecter. Voulez-vous continuer ?",
        'es': 'Advertencia: activar el modo mantenimiento expulsará de inmediato a todos los jugadores de la app, las salas y los chats de voz, y los llevará a la pantalla de mantenimiento. Solo el administrador podrá iniciar sesión. ¿Quieres continuar?',
    },
    'نعم، طرد الجميع وتفعيل الصيانة': {
        'en': 'Yes, remove everyone and enable maintenance',
        'fr': 'Oui, retirer tout le monde et activer la maintenance',
        'es': 'Sí, expulsar a todos y activar el mantenimiento',
    },
    'تم حفظ الإعدادات وحذف تنبيه الصيانة بنجاح': {
        'en': 'Settings saved and the maintenance notice deleted successfully',
        'fr': 'Paramètres enregistrés et avis de maintenance supprimé avec succès',
        'es': 'Configuración guardada y aviso de mantenimiento eliminado correctamente',
    },
    'جارِ إرسال التنبيه...': {
        'en': 'Sending the notice…',
        'fr': "Envoi de l'avis…",
        'es': 'Enviando el aviso…',
    },
    'إرسال تنبيه الصيانة لجميع اللاعبين الآن (بدون إغلاق التطبيق)': {
        'en': 'Send the maintenance notice to all players now (without closing the app)',
        'fr': "Envoyer maintenant l'avis de maintenance à tous les joueurs (sans fermer l'application)",
        'es': 'Enviar ahora el aviso de mantenimiento a todos los jugadores (sin cerrar la app)',
    },
    'تلميح: أرسل التنبيه لتحذير اللاعبين قبل تفعيل الصيانة بدقائق حتى ينهوا ألعابهم.': {
        'en': 'Tip: send the notice to warn players a few minutes before enabling maintenance so they can finish their games.',
        'fr': 'Astuce : envoyez l\'avis pour prévenir les joueurs quelques minutes avant d\'activer la maintenance, afin qu\'ils terminent leurs parties.',
        'es': 'Consejo: envía el aviso para avisar a los jugadores unos minutos antes de activar el mantenimiento y que terminen sus partidas.',
    },

    # ── الرسائل الخاصة والصوت ────────────────────────────────
    'تعذر إرسال الرسالة. يرجى المحاولة لاحقاً.': {
        'en': 'Could not send the message. Please try again later.',
        'fr': "Impossible d'envoyer le message. Veuillez réessayer plus tard.",
        'es': 'No se pudo enviar el mensaje. Inténtalo de nuevo más tarde.',
    },
    'جارٍ تسجيل رسالة صوتية...': {
        'en': 'Recording a voice message…',
        'fr': 'Enregistrement d\'un message vocal…',
        'es': 'Grabando un mensaje de voz…',
    },

    # ── الأصدقاء والمستخدمون ─────────────────────────────────
    'تعذر إرسال طلب الصداقة. يرجى المحاولة لاحقاً.': {
        'en': 'Could not send the friend request. Please try again later.',
        'fr': "Impossible d'envoyer la demande d'ami. Veuillez réessayer plus tard.",
        'es': 'No se pudo enviar la solicitud de amistad. Inténtalo de nuevo más tarde.',
    },
    '{status}. اضغط للتتبع، أو اضغط مطولاً لفتح الملف الشخصي.': {
        'en': '{status}. Tap to follow, or long press to open the profile.',
        'fr': '{status}. Appuyez pour suivre, ou appuyez longuement pour ouvrir le profil.',
        'es': '{status}. Toca para seguir, o mantén pulsado para abrir el perfil.',
    },
    '{status}. اضغط لفتح الملف الشخصي.': {
        'en': '{status}. Tap to open the profile.',
        'fr': '{status}. Appuyez pour ouvrir le profil.',
        'es': '{status}. Toca para abrir el perfil.',
    },
    'الملف الشخصي لـ {name}': {
        'en': "Profile of {name}",
        'fr': 'Profil de {name}',
        'es': 'Perfil de {name}',
    },
    '{name} متصل في الرئيسية وليس في غرفة حالياً.': {
        'en': '{name} is online on the home screen and not in a room right now.',
        'fr': "{name} est en ligne sur l'écran d'accueil et n'est pas dans une salle actuellement.",
        'es': '{name} está en línea en la pantalla de inicio y no está en una sala ahora mismo.',
    },
    'مسح': {
        'en': 'Clear',
        'fr': 'Effacer',
        'es': 'Borrar',
    },
    'أدخل كلمة المرور': {
        'en': 'Enter the password',
        'fr': 'Saisissez le mot de passe',
        'es': 'Introduce la contraseña',
    },
}

LANG_FILES = {'en': 'english', 'fr': 'french', 'es': 'spanish'}


def read(path):
    with io.open(path, encoding='utf-8') as handle:
        return handle.read().replace('\r\n', '\n')


def last_map_name(source):
    """اسم آخر خريطة في الملف — نضيف القاموس الجديد بعدها."""
    names = re.findall(
        r'^const\s+([A-Za-z_][A-Za-z0-9_]*)\s*=\s*\{', source, re.M)
    return names[-1] if names else None


def dart_quote(value):
    """يُهرّب النص ليكون حرفياً صحيحاً في Dart."""
    return value.replace('\\', '\\\\').replace("'", "\\'")


def main():
    target = os.path.join(ROOT, 'tool', 'missing_keys.json')
    if not os.path.exists(target):
        print('شغّل أولاً: python3 tool/extract_missing_keys.py')
        return 1
    with io.open(target, encoding='utf-8') as handle:
        missing = json.load(handle)
    missing_texts = {item['ar'] for item in missing}

    # تحقق: كل نص ناقص له ترجمة، ولا نص زائد في جدول الترجمة
    not_covered = missing_texts - set(TRANSLATIONS)
    extra = set(TRANSLATIONS) - missing_texts
    if not_covered:
        print('نصوص بلا ترجمة (%d):' % len(not_covered))
        for text in sorted(not_covered):
            print('  «%s»' % text)
        return 1
    if extra:
        print('ترجمات لم تعد مطلوبة (%d) — ستُضاف كمرادفات:' % len(extra))
        for text in sorted(extra):
            print('  «%s»' % text)
        print()

    added = 0
    for code, filename in LANG_FILES.items():
        path = os.path.join(STRINGS, '%s.dart' % filename)
        source = read(path)

        # النصوص الموجودة بالفعل في هذه اللغة
        present = set()
        for match in re.finditer(
                r"^\s*'((?:[^'\\]|\\.)*)':", source, re.M):
            present.add(match.group(1).replace("\\'", "'"))

        pending = [
            (text, TRANSLATIONS[text][code])
            for text in missing_texts
            if text not in present
        ]
        if not pending:
            print('%-9s لا جديد' % filename)
            continue

        lines = ['', '// نصوص أُضيفت بعد تدقيق التغطية (انظر tool/missing_keys.json).']
        lines.append('const %sCoverageFixes = {' % filename)
        for text, value in sorted(pending):
            lines.append("  '%s':" % dart_quote(text))
            lines.append("      '%s'," % dart_quote(value))
        lines.append('};')
        block = '\n'.join(lines) + '\n'

        source = source.rstrip('\n') + '\n' + block
        with io.open(path, 'w', encoding='utf-8', newline='\n') as handle:
            handle.write(source)
        added += len(pending)
        print('%-9s أُضيف %d نصاً → %sCoverageFixes'
              % (filename, len(pending), filename))

    update_catalog()
    print()
    print('المجموع: %d ترجمة في %d خريطة.' % (added, len(LANG_FILES)))
    return 0


def update_catalog():
    """يضيف الـ3 خرائط الجديدة إلى _catalog في app_strings.dart."""
    path = os.path.join(ROOT, 'lib', 'src', 'core', 'l10n', 'app_strings.dart')
    source = read(path)
    changed = False
    for code, filename in LANG_FILES.items():
        name = '%sCoverageFixes' % filename
        spread = '      ...%s,\n' % name
        block = "'%s': {" % code
        start = source.index(block)
        close = source.index('    },', start)
        if spread in source[start:close]:
            continue
        source = source[:close] + spread + source[close:]
        changed = True

    if not changed:
        print('app_strings.dart: الـ_catalog محدَّث مسبقاً.')
        return
    with io.open(path, 'w', encoding='utf-8', newline='\n') as handle:
        handle.write(source)
    print('app_strings.dart: أُضيفت الخرائط الثلاث إلى _catalog.')


if __name__ == '__main__':
    sys.exit(main())
