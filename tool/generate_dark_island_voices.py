#!/usr/bin/env python3
"""
Dark Island ElevenLabs AI Voice Pack Generator (ar / en / fr / es).

Generates cinematic, natural commentator voice clips (referencing "Guardian"
and "Runner" rather than arbitrary usernames) for offline bundled playback
when Screen Reader / TalkBack is off.

Usage:
  1) Verify manifest parity with dark_island_voice_pack.dart (no API call):
       python tool/generate_dark_island_voices.py --dry-run

  2) Generate all 4 languages using your ElevenLabs API key:
       $env:ELEVENLABS_API_KEY="sk_..."
       python tool/generate_dark_island_voices.py

Optional flags:
  --langs ar,en,fr,es   Comma-separated languages to generate
  --voice-id ID         Override ElevenLabs voice ID for all languages
  --voice-ar ID         Override Arabic voice ID
  --voice-en ID         Override English voice ID
  --voice-fr ID         Override French voice ID
  --voice-es ID         Override Spanish voice ID
  --model ID            ElevenLabs model ID (default: eleven_multilingual_v2)
  --force               Regenerate existing files
  --no-ffmpeg           Skip ffmpeg loudness normalization / silence trimming
"""

from __future__ import annotations

import argparse
import json
import os
import re
import shutil
import subprocess
import sys
import tempfile
import time
import urllib.error
import urllib.request
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
VOICE_PACK_DART = (
    ROOT / "lib/src/features/games/imported/dark-island/dark_island_voice_pack.dart"
)
OUT_BASE = ROOT / "assets/audio/games/dark-island/voices"

# Default ElevenLabs curated multilingual voice ID ("Adam" deep narrator;
# can be overridden per language via --voice-ar / --voice-en / --voice-fr / --voice-es).
DEFAULT_VOICE_IDS = {
    "ar": "pNInz6obpgDQGcFmaJgB",
    "en": "pNInz6obpgDQGcFmaJgB",
    "fr": "pNInz6obpgDQGcFmaJgB",
    "es": "pNInz6obpgDQGcFmaJgB",
}

PHRASES: dict[str, dict[str, str]] = {
    "role_spectator": {
        "ar": "أنت متفرج الآن، استمتع بمتابعة المواجهة من الخطوط الخلفية.",
        "en": "You are spectating now. Follow the battle live from the sidelines.",
        "fr": "Vous êtes spectateur. Suivez l'affrontement en direct.",
        "es": "Eres espectador ahora. Sigue la batalla desde la barrera.",
    },
    "wait_match_start": {
        "ar": "استعد، نحن بانتظار إشارة البدء واختيار الحارس.",
        "en": "Get ready, waiting for the match to start and the guardian pick.",
        "fr": "Préparez-vous, en attente du coup d'envoi et du choix de la gardienne.",
        "es": "Prepárate, esperando el inicio de la partida y la elección de guardiana.",
    },
    "mode_defense": {
        "ar": "وضعية الدفاع مفعّلة! تحكّم بالميدان وتقدّم بحذر.",
        "en": "Defense mode active! Control the field and advance with caution.",
        "fr": "Mode défense activé ! Contrôlez le terrain et avancez prudemment.",
        "es": "¡Modo defensa activado! Controla el terreno y avanza con cautela.",
    },
    "mode_attack": {
        "ar": "تم التحويل إلى وضعية الهجوم! استعد للضرب والمناورة.",
        "en": "Switched to attack mode! Get ready to strike and outmaneuver.",
        "fr": "Mode attaque activé ! Préparez-vous à frapper et manœuvrer.",
        "es": "¡Cambiado a modo ataque! Prepárate para golpear y maniobrar.",
    },
    "match_paused": {
        "ar": "توقّفت المواجهة مؤقتاً بأمر الإدارة، بانتظار استئناف اللعب.",
        "en": "Match paused by the host. Standing by to resume play.",
        "fr": "Partie mise en pause par l'hôte, en attente de reprise.",
        "es": "Partida pausada por el anfitrión, esperando reanudación.",
    },
    "match_resumed": {
        "ar": "عادت المواجهة من جديد! المؤقتات تعمل الآن.",
        "en": "Play has resumed! All clocks are running again.",
        "fr": "La partie reprend ! Tous les chronos sont relancés.",
        "es": "¡Se reanuda el combate! Todos los relojes vuelven a correr.",
    },
    "wall_collision": {
        "ar": "اصطدام بالجدار! الطريق مسدود من هذا الاتجاه.",
        "en": "Wall collision! The path is blocked that way.",
        "fr": "Collision contre le mur ! La voie est bloquée.",
        "es": "¡Choque contra el muro! El camino está bloqueado ahí.",
    },
    "already_at_start": {
        "ar": "أنت عند بداية المسار، لا يمكنك التراجع أكثر.",
        "en": "You are at the start of the track. You cannot step back further.",
        "fr": "Vous êtes au début de la piste, impossible de reculer plus.",
        "es": "Estás al inicio del camino, no puedes retroceder más.",
    },
    "already_at_end": {
        "ar": "وصلت إلى نهاية المسار، عُد للخلف أو بدّل المنطقة.",
        "en": "End of the track reached. Step back or switch region.",
        "fr": "Fin de piste atteinte, reculez ou changez de région.",
        "es": "Has llegado al final del camino, retrocede o cambia de región.",
    },
    "cooldown_locked": {
        "ar": "سلاحك يلتقط أنفاسه! انتظر لحظات قبل الهجوم التالي.",
        "en": "Weapon cooling down! Wait briefly before your next strike.",
        "fr": "Arme en recharge ! Patientez un instant avant la prochaine frappe.",
        "es": "¡Arma en enfriamiento! Espera un momento antes de volver a atacar.",
    },
    "attack_wait_2s": {
        "ar": "المجال مشغول بضربة أخرى، انتظر ثانيتين ثم انقضّ!",
        "en": "One attack is already locked in! Wait two seconds, then strike.",
        "fr": "Une autre attaque est en cours, attendez deux secondes !",
        "es": "¡Ataque bloqueado por otro golpe! Espera dos segundos.",
    },
    "attack_wait_1s": {
        "ar": "ثانية واحدة فقط ثم اهجم فوراً!",
        "en": "One second left, get ready to strike!",
        "fr": "Plus qu'une seconde, préparez-vous à frapper !",
        "es": "¡Solo un segundo más y ataca!",
    },
    "attack_ready_now": {
        "ar": "انتهت المهلة، اهجم الآن!",
        "en": "Cooldown clear, strike now!",
        "fr": "Délai terminé, attaquez maintenant !",
        "es": "¡Tiempo cumplido, ataca ahora!",
    },
    "no_attack_cards": {
        "ar": "نفدت بطاقات الهجوم لديك في هذه المرحلة!",
        "en": "You are out of attack cards for this phase!",
        "fr": "Vous n'avez plus de cartes d'attaque pour cette phase !",
        "es": "¡Te quedaste sin cartas de ataque en esta fase!",
    },
    "no_speed_cards": {
        "ar": "لا تملك بطاقة سرعة الآن.",
        "en": "No speed cards remaining.",
        "fr": "Plus aucune carte de vitesse disponible.",
        "es": "No te quedan cartas de velocidad.",
    },
    "no_invis_cards": {
        "ar": "لا تملك بطاقة اختفاء الآن.",
        "en": "No invisibility cards remaining.",
        "fr": "Plus aucune carte d'invisibilité disponible.",
        "es": "No te quedan cartas de invisibilidad.",
    },
    "no_rescue_cards": {
        "ar": "لا تملك بطاقة إنقاذ الآن.",
        "en": "No rescue cards remaining.",
        "fr": "Plus aucune carte de sauvetage disponible.",
        "es": "No te quedan cartas de rescate.",
    },
    "effect_already_active": {
        "ar": "هذا التأثير لا يزال نشطاً لديك بالفعل.",
        "en": "That effect is already active on you.",
        "fr": "Cet effet est déjà actif sur vous.",
        "es": "Ese efecto ya está activo en ti.",
    },
    "card_not_available": {
        "ar": "هذه القدرة غير متاحة في هذه المرحلة.",
        "en": "That ability is unavailable in this phase.",
        "fr": "Cette capacité est indisponible dans cette phase.",
        "es": "Esa habilidad no está disponible en esta fase.",
    },
    "out_of_range": {
        "ar": "الخصم خارج المدى أو الاتجاه! وجّه نظرك واقترب أكثر.",
        "en": "Target out of range or wrong facing direction! Turn and close the gap.",
        "fr": "Cible hors de portée ou mauvais sens ! Tournez-vous et approchez.",
        "es": "¡Objetivo fuera de alcance o mal orientado! Gira y acércate.",
    },
    "engagement_disabled": {
        "ar": "أنت محاصر في اشتباك! الدفاع معطّل، نفّذ هجمة مضادة للأسفل فوراً!",
        "en": "Locked in combat! Defense is disabled, swipe down to counterattack!",
        "fr": "Piégé au corps à corps ! Défense coupée, contre-attaquez vers le bas !",
        "es": "¡Atrapado en combate! Defensa desactivada, ¡contraataca hacia abajo!",
    },
    "claim_encounter_ok": {
        "ar": "تم حجز المواجهة الفردية! الميدان لكما الآن.",
        "en": "Encounter claimed! It's one-on-one now.",
        "fr": "Duel réservé ! Le face-à-face commence.",
        "es": "¡Duelo reservado! El mano a mano es vuestro.",
    },
    "claim_encounter_fail": {
        "ar": "تعذّر حجز المواجهة، شروط المسافة أو المرحلة غير مكتملة.",
        "en": "Cannot claim the encounter right now.",
        "fr": "Impossible de réserver le duel pour l'instant.",
        "es": "No se puede reservar el enfrentamiento ahora.",
    },
    "claim_encounter_free": {
        "ar": "انفك حجز المواجهة وعاد الميدان مفتوحاً.",
        "en": "Encounter claim released. The field is open again.",
        "fr": "La réservation du duel est levée.",
        "es": "Se liberó la reserva del enfrentamiento.",
    },
    "airdrop_too_far": {
        "ar": "أنت بعيد عن صندوق الإمداد، اقترب خطوات إضافية.",
        "en": "Too far from the supply crate. Move closer first.",
        "fr": "Trop loin de la caisse de ravitaillement, approchez davantage.",
        "es": "Estás muy lejos de la caja de suministro, acércate más.",
    },
    "no_rescue_target": {
        "ar": "لا يوجد هارب مشتبك بحاجة للإنقاذ الآن.",
        "en": "No engaged runner needs rescuing right now.",
        "fr": "Aucun fuyard engagé n'a besoin d'être secouru.",
        "es": "Ningún fugitivo atrapado necesita rescate ahora.",
    },
    "solo_runner_no_allies": {
        "ar": "أنت الهارب الوحيد في هذه المرحلة، البطاقة تتحول للاختفاء في المرحلة الرابعة.",
        "en": "You are the lone runner here. Invisibility unlocks in phase four.",
        "fr": "Vous êtes le seul fuyard. L'invisibilité arrive en phase quatre.",
        "es": "Eres el único fugitivo. La invisibilidad llega en la fase cuatro.",
    },
    "no_active_effect": {
        "ar": "لا يوجد أي تأثير زمني مفعّل لديك الآن.",
        "en": "No timed effect is currently active.",
        "fr": "Aucun effet temporaire n'est actif.",
        "es": "No tienes ningún efecto temporal activo.",
    },
    "hold_for_airdrop": {
        "ar": "استمر بالضغط ثانية ونصف لفتح صندوق الإمداد.",
        "en": "Hold for one and a half seconds to unlock the supply crate.",
        "fr": "Maintenez appuyé une seconde et demie pour ouvrir la caisse.",
        "es": "Mantén pulsado un segundo y medio para abrir el suministro.",
    },
    "airdrop_near_hint": {
        "ar": "صندوق الإمداد أمامك! اضغط مطولاً لفتحه.",
        "en": "Supply crate right ahead! Long-press to unlock.",
        "fr": "Caisse de ravitaillement juste devant ! Appuyez longuement.",
        "es": "¡Caja de suministro delante! Mantén pulsado para abrirla.",
    },
    "guardian_hidden_radar": {
        "ar": "الحارسة متخفية في الظلام الآن، موقعها مجهول!",
        "en": "The guardian is hidden in stealth! Location unknown.",
        "fr": "La gardienne est dissimulée dans l'ombre, position inconnue !",
        "es": "¡La guardiana está oculta en sigilo, ubicación desconocida!",
    },
    "guardian_away_silent": {
        "ar": "الخطر يتراجع، الحارسة تبتعد عنك.",
        "en": "The threat eases, the guardian is moving away.",
        "fr": "La menace s'éloigne, la gardienne prend de la distance.",
        "es": "El peligro se aleja, la guardiana pierde distancia.",
    },
    "no_companions_alive": {
        "ar": "لا يوجد هاربون أحياء في الميدان حالياً.",
        "en": "No runners detected in the field right now.",
        "fr": "Aucun fuyard détecté sur le terrain.",
        "es": "No hay fugitivos en el terreno ahora mismo.",
    },
    "status_effect_speed": {
        "ar": "بطاقة السرعة نشطة.",
        "en": "Speed boost is active.",
        "fr": "Bonus de vitesse actif.",
        "es": "Efecto de velocidad activo.",
    },
    "status_effect_invis": {
        "ar": "بطاقة الاختفاء نشطة.",
        "en": "Invisibility is active.",
        "fr": "Invisibilité active.",
        "es": "Invisibilidad activa.",
    },
    "turn_forward": {
        "ar": "تواجه الأمام الآن!",
        "en": "Facing forward now!",
        "fr": "Vous faites face vers l'avant !",
        "es": "¡Mirando hacia adelante ahora!",
    },
    "turn_backward": {
        "ar": "تواجه الخلف الآن!",
        "en": "Facing backward now!",
        "fr": "Vous faites face vers l'arrière !",
        "es": "¡Mirando hacia atrás ahora!",
    },
    "plane_welcome_runner": {
        "ar": "وصلنا سماء الجزيرة! اقفز بالمسح للأسفل أو النقر مرتين قبل تحطم الطائرة!",
        "en": "Over the island now! Swipe down or double-tap to jump before crash!",
        "fr": "Au-dessus de l'île ! Glissez vers le bas ou double-tapez pour sauter !",
        "es": "¡Sobrevolando la isla! ¡Desliza abajo o toca dos veces para saltar!",
    },
    "plane_welcome_guardian": {
        "ar": "بدأت المعركة! أنت حارس الجزيرة، ترقّب هبوط الهاربين من السماء!",
        "en": "The hunt begins! You are the guardian, await the runners' landing!",
        "fr": "La chasse commence ! Vous êtes la gardienne, guettez l'atterrissage !",
        "es": "¡Comienza la caza! Eres la guardiana, espera el descenso de los fugitivos!",
    },
    "plane_waiting_allies": {
        "ar": "تم الهبوط بنجاح، بانتظار قفز بقية الهاربين.",
        "en": "Touchdown confirmed, waiting for the other runners to jump.",
        "fr": "Atterrissage réussi, en attente des autres fuyards.",
        "es": "Aterrizaje seguro, esperando al resto de fugitivos.",
    },
    "plane_jumped_self": {
        "ar": "قفزة موفقة! هبطت الآن مع لحظتين محميتين في",
        "en": "Clean jump! Touchdown with brief spawn shield in",
        "fr": "Saut parfait ! Vous atterrissez avec protection brève dans",
        "es": "¡Salto limpio! Aterrizas con protección inicial en",
    },
    "plane_runner_jumped": {
        "ar": "هارب جديد هبط للتو على الجزيرة!",
        "en": "A runner just touched down on the island!",
        "fr": "Un fuyard vient d'atterrir sur l'île !",
        "es": "¡Un fugitivo acaba de aterrizar en la isla!",
    },
    "plane_runner_crashed": {
        "ar": "تأخر أحد الهاربين عن القفز وأُقصي في تحطم الطائرة!",
        "en": "A runner failed to jump in time and was eliminated!",
        "fr": "Un fuyard a raté le saut et s'est écrasé !",
        "es": "¡Un fugitivo no saltó a tiempo y fue eliminado!",
    },
    "plane_crash_self": {
        "ar": "انتهى وقت الطائرة قبل القفز! تحطمت الطائرة وخسرت المواجهة.",
        "en": "Time ran out before jumping! The plane crashed and you are out.",
        "fr": "Délai expiré dans l'avion ! Crash fatal et défaite.",
        "es": "¡Se acabó el tiempo en el avión! Caíste eliminado.",
    },
    "plane_all_landed": {
        "ar": "اكتمل الإنزال الجوي، بدأت المطاردة الحقيقية!",
        "en": "Air drop complete! Let the real hunt begin!",
        "fr": "Parachutage terminé ! La vraie traque commence !",
        "es": "¡Despliegue completo! ¡Que empiece la cacería!",
    },
    "phase_new_guardian": {
        "ar": "تنطلق الآن بحارسة جديدة وأقوى!",
        "en": "underway with a stronger guardian!",
        "fr": "lancée avec une gardienne plus forte !",
        "es": "arranca con una guardiana más fuerte!",
    },
    "phase_final_runner": {
        "ar": "تأهلت بجدارة إلى المرحلة الخامسة الحاسمة!",
        "en": "You qualified for the final fifth phase!",
        "fr": "Vous êtes qualifié pour l'ultime phase cinq !",
        "es": "¡Te clasificaste para la gran fase cinco final!",
    },
    "phase_final_other": {
        "ar": "تأهل أحد الهاربين إلى المرحلة الخامسة الحاسمة!",
        "en": "A runner has reached the decisive final phase!",
        "fr": "Un fuyard accède à l'ultime phase décisive !",
        "es": "¡Un fugitivo ha llegado a la fase final decisiva!",
    },
    "phase_final_start": {
        "ar": "المرحلة الخامسة النهائية تبدأ الآن! المواجهة على أشدها!",
        "en": "The final fifth phase begins now! Showdown time!",
        "fr": "La cinquième et dernière phase commence maintenant !",
        "es": "¡La quinta fase final empieza ahora! ¡Duelo decisivo!",
    },
    "attack_available": {
        "ar": "المجال مفتوح للهجوم الآن!",
        "en": "Attack window open now!",
        "fr": "Fenêtre d'attaque disponible maintenant !",
        "es": "¡Ataque disponible ahora!",
    },
    "engage_start_runner": {
        "ar": "اشتباك مباشر! لا يمكنك المشي، اسحب للأسفل للهجمة المضادة ودفع الحارس خمسة أمتار!",
        "en": "Close combat engaged! You cannot walk, swipe down to counterattack and push the guardian five meters back!",
        "fr": "Combat rapproché engagé ! Impossible de fuir à pied, glissez vers le bas pour contre-attaquer et repousser la gardienne de cinq mètres !",
        "es": "¡Combate cuerpo a cuerpo! No puedes caminar, desliza abajo para contraatacar y empujar a la guardiana cinco metros atrás!",
    },
    "engage_start_guardian": {
        "ar": "أمسكت بالهارب في قبضة الاشتباك! اسحب للأسفل لإنهاء المهمة!",
        "en": "You locked the runner in melee combat! Swipe down to finish the strike!",
        "fr": "Vous bloquez le fuyard au corps à corps ! Glissez vers le bas pour frapper !",
        "es": "¡Atrapaste al fugitivo en combate! Desliza abajo para rematarlo!",
    },
    "engage_start_other": {
        "ar": "اشتباك ناري يشتعل في الجزيرة! الحارس يطوّق أحد الهاربين!",
        "en": "Combat erupts on the island! The guardian has cornered a runner!",
        "fr": "Un duel éclate sur l'île ! La gardienne a bloqué un fuyard !",
        "es": "¡Estalla un combate en la isla! ¡La guardiana ha acorralado a un fugitivo!",
    },
    "engage_break_runner": {
        "ar": "يا لها من هجمة مضادة! دفعت الحارس خمسة أمتار للخلف وتنفّست الحرية!",
        "en": "Brilliant counterattack! You knocked the guardian back five meters and broke free!",
        "fr": "Superbe contre-attaque ! Vous repoussez la gardienne de cinq mètres et vous libérez !",
        "es": "¡Gran contraataque! Empujaste cinco metros a la guardiana y quedaste libre!",
    },
    "engage_break_guardian": {
        "ar": "هجمة مضادة خاطفة! تراجعت خمسة أمتار وانفلت الهارب من قبضتك!",
        "en": "Counterattack landed! You were pushed back five meters and lost the hold!",
        "fr": "Contre-attaque subie ! Vous reculez de cinq mètres et le fuyard s'échappe !",
        "es": "¡Contraataque recibido! Retrocediste cinco metros y el fugitivo se liberó!",
    },
    "engage_break_other": {
        "ar": "فكّ الهارب الحصار بهجمة مضادة رائعة ودفع الحارس للخلف!",
        "en": "The runner broke free with a sharp counterattack and pushed the guardian back!",
        "fr": "Le fuyard s'est libéré par une contre-attaque nette !",
        "es": "¡El fugitivo rompió el cerco con un gran contraataque!",
    },
    "engage_end": {
        "ar": "انفكّ الاشتباك وعادت المطاردة المفتوحة!",
        "en": "Combat engagement broken, open chase resumes!",
        "fr": "L'engagement est rompu, la poursuite reprend !",
        "es": "¡Terminó el cuerpo a cuerpo, sigue la persecución!",
    },
    "runner_attack_hit_self": {
        "ar": "ضربة مباشرة متقنة على الحارسة!",
        "en": "Clean direct hit on the guardian!",
        "fr": "Frappe directe réussie sur la gardienne !",
        "es": "¡Golpe directo perfecto sobre la guardiana!",
    },
    "runner_attack_hit_other": {
        "ar": "أحد الهاربين يسدد ضربة جريئة نحو الحارسة!",
        "en": "A bold strike lands on the guardian!",
        "fr": "Un fuyard place une belle attaque sur la gardienne !",
        "es": "¡Un fugitivo conecta un golpe audaz sobre la guardiana!",
    },
    "guardian_attack_hit_self": {
        "ar": "الحارسة تصيبك بضربة قاسية! احذر على حياتك!",
        "en": "The guardian lands a heavy blow on you! Watch out!",
        "fr": "La gardienne vous inflige un coup sévère ! Attention !",
        "es": "¡La guardiana te alcanza con un golpe duro! ¡Cuidado!",
    },
    "guardian_attack_hit_other": {
        "ar": "الحارسة تصيب أحد الهاربين بضربة قوية!",
        "en": "The guardian strikes a runner hard!",
        "fr": "La gardienne touche durement un fuyard !",
        "es": "¡La guardiana golpea con fuerza a un fugitivo!",
    },
    "rescue_self": {
        "ar": "عملية إنقاذ بطولية! نُقلت سريعاً إلى المنطقة الوسطى الآمنة.",
        "en": "Heroic rescue! You were pulled safely to the center zone.",
        "fr": "Sauvetage héroïque ! Vous rejoignez le Centre en sécurité.",
        "es": "¡Rescate heroico! Te trasladaron a salvo a la zona Centro.",
    },
    "rescue_by_self": {
        "ar": "أنقذت رفيقك في اللحظة الحرجة ونقلته للمنطقة الآمنة!",
        "en": "Clutch save! You rescued your teammate to safety!",
        "fr": "Sauvetage décisif ! Vous mettez votre équipier à l'abri !",
        "es": "¡Salvada decisiva! Pusiste a salvo a tu compañero.",
    },
    "rescue_other": {
        "ar": "إنقاذ خاطف! أحد الهاربين ينتقل إلى بر الأمان.",
        "en": "Quick rescue! A runner reaches safe ground.",
        "fr": "Sauvetage éclair ! Un fuyard retrouve la zone sûre.",
        "es": "¡Rescate relámpago! Un fugitivo llega a zona segura.",
    },
    "runner_eliminated_self": {
        "ar": "سقطت في الميدان وتم إقصاؤك من المباراة!",
        "en": "You fell in combat and have been eliminated!",
        "fr": "Vous êtes tombé au combat et éliminé de la partie !",
        "es": "¡Has caído en combate y quedaste eliminado!",
    },
    "runner_eliminated_other": {
        "ar": "أُقصي أحد الهاربين من المنافسة!",
        "en": "One runner has been eliminated!",
        "fr": "Un fuyard vient d'être éliminé !",
        "es": "¡Un fugitivo ha sido eliminado!",
    },
    "guardian_defeated": {
        "ar": "سقطت حارسة الظلام أخيراً! الانتصار يقترب خطوة جديدة!",
        "en": "The dark guardian falls! Victory draws closer!",
        "fr": "La gardienne tombe enfin ! La victoire approche !",
        "es": "¡Cae la guardiana oscura! ¡La victoria está más cerca!",
    },
    "invis_self": {
        "ar": "تفعّل الاختفاء! أصبحت شبحاً لدقيقة كاملة.",
        "en": "Invisibility active! You vanish for one full minute.",
        "fr": "Invisibilité activée ! Vous disparaissez pendant une minute.",
        "es": "¡Invisibilidad activada! Desapareces durante un minuto.",
    },
    "invis_other": {
        "ar": "توارى أحد اللاعبين في الظل لمدة دقيقة!",
        "en": "A competitor vanishes into stealth for a minute!",
        "fr": "Un joueur se fond dans l'ombre pendant une minute !",
        "es": "¡Un competidor se oculta en las sombras un minuto!",
    },
    "invis_end_self": {
        "ar": "انتهى وقت الاختفاء، عُدت ظاهراً للجميع!",
        "en": "Invisibility expired! You are visible again.",
        "fr": "Invisibilité terminée, vous êtes de nouveau visible !",
        "es": "¡Se acabó la invisibilidad, vuelves a ser visible!",
    },
    "invis_end_other": {
        "ar": "انكشف الاختفاء وعاد أحد اللاعبين إلى الظهور!",
        "en": "Stealth wears off and a competitor reappears!",
        "fr": "La furtivité se dissipe, un joueur redevient visible !",
        "es": "¡Termina el sigilo y un rival vuelve a aparecer!",
    },
    "speed_self": {
        "ar": "تفعّلت السرعة الفائقة! خطوة مضاعفة لدقيقتين!",
        "en": "Hyper speed activated! Double steps for two minutes!",
        "fr": "Super vitesse activée ! Double pas pendant deux minutes !",
        "es": "¡Velocidad turbo activada! Paso doble durante dos minutos!",
    },
    "speed_other": {
        "ar": "اندفاع خاطف! فعّل أحد اللاعبين زيادة السرعة لدقيقتين!",
        "en": "Sudden surge! Someone triggered speed boost for two minutes!",
        "fr": "Accélération soudaine ! Un joueur active la vitesse !",
        "es": "¡Impulso veloz! Alguien activó la velocidad dos minutos!",
    },
    "speed_end_self": {
        "ar": "انتهى مفعول السرعة، عادت حركتك للوتيرة العادية.",
        "en": "Speed boost ended, pace back to normal.",
        "fr": "Fin de la vitesse, retour à l'allure normale.",
        "es": "Terminó la velocidad, vuelves al ritmo normal.",
    },
    "speed_end_other": {
        "ar": "تراجع مفعول السرعة لدى أحد اللاعبين.",
        "en": "A player's speed boost has worn off.",
        "fr": "Le bonus de vitesse d'un joueur prend fin.",
        "es": "El aumento de velocidad de un jugador ha terminado.",
    },
    "airdrop_spawned": {
        "ar": "إنزال إمداد ثمين يسقط الآن في",
        "en": "Valuable supply crate dropping now in",
        "fr": "Ravitaillement précieux largué dans",
        "es": "¡Caja de suministro valiosa cayendo ahora en",
    },
    "airdrop_claimed_runner": {
        "ar": "التقط أحد الهاربين صندوق الإمداد وحصل على",
        "en": "A runner secured the supply crate and earned",
        "fr": "Un fuyard rafle la caisse et obtient",
        "es": "¡Un fugitivo tomó el suministro y consiguió",
    },
    "airdrop_claimed_guardian": {
        "ar": "استولت الحارسة على صندوق الإمداد وحصلت على",
        "en": "The guardian seized the supply crate and gained",
        "fr": "La gardienne s'empare du ravitaillement et gagne",
        "es": "¡La guardiana capturó el suministro y obtuvo",
    },
    "airdrop_expired": {
        "ar": "فاتت الفرصة، انتهت صلاحية صندوق الإمداد واختفى!",
        "en": "Chance missed! The supply crate expired and vanished!",
        "fr": "Occasion manquée, la caisse vient de disparaître !",
        "es": "¡Oportunidad perdida, la caja desapareció!",
    },
    "player_disconnected": {
        "ar": "انقطع اتصال أحد المنافسين، جاري انتظار عودته.",
        "en": "A competitor disconnected. Awaiting reconnection.",
        "fr": "Un joueur a perdu la connexion, attente de son retour.",
        "es": "Un rival se desconectó. Esperando su regreso.",
    },
    "player_reconnected": {
        "ar": "عاد اللاعب المفقود إلى أرض الجزيرة من جديد!",
        "en": "The disconnected player is back on the island!",
        "fr": "Le joueur déconnecté est de retour sur l'île !",
        "es": "¡El jugador desconectado ha regresado a la isla!",
    },
    "match_won_runners": {
        "ar": "نهاية أسطورية! نجح الهاربون في الصمود وحسموا المراحل الخمس!",
        "en": "Legendary finish! The runners conquered all five phases!",
        "fr": "Final légendaire ! Les fuyards remportent les cinq phases !",
        "es": "¡Final legendario! ¡Los fugitivos superaron las cinco fases!",
    },
    "match_won_guardian": {
        "ar": "سيطرة مطلقة! الحارسة تحسم المعركة وتقصي جميع الهاربين!",
        "en": "Total dominance! The guardian sweeps every runner off the island!",
        "fr": "Domination totale ! La gardienne élimine tous les fuyards !",
        "es": "¡Dominio absoluto! ¡La guardiana elimina a todos los fugitivos!",
    },
    "gesture_help_all": {
        "ar": "إصبع واحد: للأعلى أو الأسفل أو اليسار للتحرك والبطاقات، ولليمين لتبديل الدفاع والهجوم. إصبعان: للأعلى للرادار، وللأسفل للرفاق أو التأثير، ولليسار لعكس الاتجاه، ولليمين لحجز المواجهة أو وقت التأثير. نقر مرتين لقراءة حالتك، وضغط مطول لفتح الإمداد.",
        "en": "One finger: up, down, or left to move and play cards, right switches defence and attack. Two fingers: up for radar, down for allies or effect timer, left to turn around, right to claim encounter or check timer. Double-tap reads live status, long-press opens crates.",
        "fr": "Un doigt : haut, bas ou gauche pour agir, droite bascule défense et attaque. Deux doigts : haut pour le radar, bas pour alliés ou effet, gauche demi-tour, droite duel ou minuteur. Double tap pour l'état, appui long pour la caisse.",
        "es": "Un dedo: arriba, abajo o izquierda para moverte o usar cartas, derecha alterna defensa y ataque. Dos dedos: arriba para radar, abajo para aliados o efecto, izquierda girar, derecha duelo o tiempo. Doble toque estado, mantener abrir caja.",
    },
    "hint_defense_full": {
        "ar": "وضع الدفاع: للأعلى للتقدم، للأسفل للتقهقر، لليسار للمنطقة التالية، ولليمين للهجوم.",
        "en": "Defense mode: swipe up forward, down back, left next zone, right attack mode.",
        "fr": "Mode défense : haut avancer, bas reculer, gauche région suivante, droite attaque.",
        "es": "Modo defensa: arriba avanzar, abajo retroceder, izquierda siguiente zona, derecha ataque.",
    },
    "hint_attack_guardian": {
        "ar": "وضع الهجوم: للأعلى للاختفاء، للأسفل للهجوم، لليسار للسرعة، ولليمين للدفاع.",
        "en": "Attack mode: swipe up invisibility, down attack, left speed, right defense mode.",
        "fr": "Mode attaque : haut invisibilité, bas attaquer, gauche vitesse, droite défense.",
        "es": "Modo ataque: arriba invisibilidad, abajo atacar, izquierda velocidad, derecha defensa.",
    },
    "hint_attack_rescue": {
        "ar": "وضع الهجوم: للأعلى لإنقاذ مشتبك، للأسفل للهجوم، لليسار للسرعة، ولليمين للدفاع.",
        "en": "Attack mode: swipe up rescue, down attack, left speed, right defense mode.",
        "fr": "Mode attaque : haut sauvetage, bas attaquer, gauche vitesse, droite défense.",
        "es": "Modo ataque: arriba rescate, abajo atacar, izquierda velocidad, derecha defensa.",
    },
    "hint_attack_stealth": {
        "ar": "وضع الهجوم: للأعلى للاختفاء، للأسفل للهجوم، لليسار للسرعة، ولليمين للدفاع.",
        "en": "Attack mode: swipe up invisibility, down attack, left speed, right defense mode.",
        "fr": "Mode attaque : haut invisibilité, bas attaquer, gauche vitesse, droite défense.",
        "es": "Modo ataque: arriba invisibilidad, abajo atacar, izquierda velocidad, derecha defensa.",
    },
    "hint_attack_basic": {
        "ar": "وضع الهجوم: للأسفل للهجوم، لليسار للسرعة، ولليمين للعودة للدفاع.",
        "en": "Attack mode: swipe down attack, left speed, right back to defense.",
        "fr": "Mode attaque : bas attaquer, gauche vitesse, droite retour défense.",
        "es": "Modo ataque: abajo atacar, izquierda velocidad, derecha volver a defensa.",
    },
    "reward_attack": {
        "ar": "بطاقة هجوم إضافية!",
        "en": "an extra attack card!",
        "fr": "une carte d'attaque supplémentaire !",
        "es": "¡una carta de ataque adicional!",
    },
    "reward_speed": {
        "ar": "بطاقة سرعة مضاعفة!",
        "en": "a speed boost card!",
        "fr": "une carte de vitesse doublée !",
        "es": "¡una carta de velocidad doble!",
    },
    "reward_invisibility": {
        "ar": "بطاقة اختفاء نادرة!",
        "en": "a rare invisibility card!",
        "fr": "une rare carte d'invisibilité !",
        "es": "¡una rara carta de invisibilidad!",
    },
    "reward_health": {
        "ar": "حقيبة إسعاف وشفاء!",
        "en": "a medical healing kit!",
        "fr": "une trousse de soin !",
        "es": "¡un botiquín de curación!",
    },
    "reward_extra": {
        "ar": "عتاداً إضافياً!",
        "en": "bonus gear!",
        "fr": "du matériel bonus !",
        "es": "¡equipo adicional!",
    },
    "region_north": {
        "ar": "المنطقة الشمالية",
        "en": "North Zone",
        "fr": "Zone Nord",
        "es": "Zona Norte",
    },
    "region_south": {
        "ar": "المنطقة الجنوبية",
        "en": "South Zone",
        "fr": "Zone Sud",
        "es": "Zona Sur",
    },
    "region_east": {
        "ar": "المنطقة الشرقية",
        "en": "East Zone",
        "fr": "Zone Est",
        "es": "Zona Este",
    },
    "region_west": {
        "ar": "المنطقة الغربية",
        "en": "West Zone",
        "fr": "Zone Ouest",
        "es": "Zona Oeste",
    },
    "region_center": {
        "ar": "المنطقة الوسطى",
        "en": "Center Zone",
        "fr": "Zone Centre",
        "es": "Zona Centro",
    },
    "prox_approach_10": {
        "ar": "تنبيه! الحارس يقترب منك على بعد عشرة أمتار!",
        "en": "Alert! Guardian closing in at ten meters!",
        "fr": "Alerte ! La gardienne approche à dix mètres !",
        "es": "¡Alerta! ¡La guardiana se acerca a diez metros!",
    },
    "prox_approach_8": {
        "ar": "احذر! الحارس صار على بعد ثمانية أمتار فقط!",
        "en": "Watch out! Guardian only eight meters away!",
        "fr": "Attention ! La gardienne n'est plus qu'à huit mètres !",
        "es": "¡Cuidado! ¡La guardiana está a solo ocho metros!",
    },
    "prox_approach_5": {
        "ar": "خطر داهم! الحارس خلفك أو أمامك على مسافة خمسة أمتار!",
        "en": "Immediate danger! Guardian within five meters!",
        "fr": "Danger imminent ! La gardienne est à cinq mètres !",
        "es": "¡Peligro inminente! ¡La guardiana a cinco metros!",
    },
    "prox_retreat_10": {
        "ar": "الحارس يتراجع الآن لمسافة عشرة أمتار.",
        "en": "Guardian pulling back to ten meters.",
        "fr": "La gardienne s'écarte à dix mètres.",
        "es": "La guardiana se aleja a diez metros.",
    },
    "prox_retreat_8": {
        "ar": "الحارس يبتعد نحو ثمانية أمتار.",
        "en": "Guardian stepping back to eight meters.",
        "fr": "La gardienne s'éloigne à huit mètres.",
        "es": "La guardiana retrocede a ocho metros.",
    },
    "prox_retreat_5": {
        "ar": "الحارس يبتعد الآن عن مسافة خمسة أمتار.",
        "en": "Guardian moving past five meters away.",
        "fr": "La gardienne s'écarte des cinq mètres.",
        "es": "La guardiana se aparta de los cinco metros.",
    },
    "unit_meters": {
        "ar": "متر",
        "en": "meters",
        "fr": "mètres",
        "es": "metros",
    },
    "unit_phase_prefix": {
        "ar": "المرحلة",
        "en": "Phase",
        "fr": "Phase",
        "es": "Fase",
    },
    "unit_strikes_left_guardian": {
        "ar": "ضربات متبقية للحارسة",
        "en": "strikes left on guardian",
        "fr": "coups restants pour la gardienne",
        "es": "golpes restantes de la guardiana",
    },
    "unit_strikes_left_self": {
        "ar": "ضربات متبقية لك",
        "en": "strikes remaining for you",
        "fr": "coups restants pour vous",
        "es": "golpes restantes para ti",
    },
    "unit_radar_guardian_is_in": {
        "ar": "رادار: الحارسة الآن في",
        "en": "Radar: guardian spotted in",
        "fr": "Radar : la gardienne est en",
        "es": "Radar: guardiana detectada en",
    },
    "unit_radar_runner_in": {
        "ar": "أحد الهاربين رُصد في",
        "en": "Runner spotted in",
        "fr": "Fuyard détecté en",
        "es": "Fugitivo detectado en",
    },
    "unit_minutes_left": {
        "ar": "دقيقة و",
        "en": "minutes and",
        "fr": "minutes et",
        "es": "minutos y",
    },
    "unit_seconds_left": {
        "ar": "ثانية متبقية",
        "en": "seconds left",
        "fr": "secondes restantes",
        "es": "segundos restantes",
    },
    "unit_jump_seconds_left": {
        "ar": "ثوانٍ متبقية للقفز!",
        "en": "seconds left to jump!",
        "fr": "secondes pour sauter !",
        "es": "segundos para saltar!",
    },
    "unit_attack_wait_seconds": {
        "ar": "ثوانٍ ثم اهجم!",
        "en": "seconds then strike!",
        "fr": "secondes avant de frapper !",
        "es": "segundos y ataca!",
    },
    "unit_strike_num_prefix": {
        "ar": "الضربة",
        "en": "Strike",
        "fr": "Frappe",
        "es": "Golpe",
    },
    "runner_struck_self_next": {
        "ar": "، الضربة التالية بعد ثانيتين!",
        "en": ", next strike in two seconds!",
        "fr": ", coup suivant dans deux secondes !",
        "es": ", próximo golpe en dos segundos!",
    },
    "runner_struck_other_prefix": {
        "ar": "تلقى أحد الهاربين الضربة",
        "en": "A runner took strike",
        "fr": "Un fuyard subit la frappe",
        "es": "Un fugitivo recibió el golpe",
    },
    "match_stopped": {
        "ar": "انتهت المباراة الآن وتوقفت المواجهة.",
        "en": "The match has ended now.",
        "fr": "La partie est terminée.",
        "es": "La partida ha terminado.",
    },
    "result_win": {
        "ar": "مبروك الفوز! انتصار مستحق في جزيرة الظلام!",
        "en": "Victory! A well-earned triumph on Dark Island!",
        "fr": "Victoire ! Un triomphe mérité sur l'Île Sombre !",
        "es": "¡Victoria! ¡Un triunfo merecido en la Isla Oscura!",
    },
    "result_loss": {
        "ar": "حظاً أوفر في المواجهة القادمة.",
        "en": "Better luck next match.",
        "fr": "Meilleure chance pour la prochaine partie.",
        "es": "Mejor suerte en la próxima partida.",
    },
    "err_wrong_region": {
        "ar": "الحارسة في منطقة أخرى! انتقل إلى منطقتها أولاً ثم اهجم.",
        "en": "Guardian is in another zone! Switch to her zone first, then strike.",
        "fr": "La gardienne est ailleurs ! Changez de zone avant d'attaquer.",
        "es": "¡La guardiana está en otra zona! Muévete a su zona y ataca.",
    },
    "err_wrong_direction": {
        "ar": "أنت لا تواجه الهدف! التفّ في اتجاهه ثم اهجم.",
        "en": "Wrong facing direction! Turn toward your target, then strike.",
        "fr": "Mauvaise orientation ! Tournez-vous vers la cible pour frapper.",
        "es": "¡Dirección opuesta! Gira hacia el objetivo y luego ataca.",
    },
    "err_target_far": {
        "ar": "الهدف بعيد عنك! اقترب حتى عشرة أمتار ثم اهجم.",
        "en": "Target too far! Close in within ten meters, then strike.",
        "fr": "Cible trop loin ! Approchez à dix mètres pour frapper.",
        "es": "¡Objetivo lejos! Acércate a diez metros antes de atacar.",
    },
    "err_guardian_engaged": {
        "ar": "لا يمكنك الهجوم الآن، الحارسة مشتبكة مع هارب آخر!",
        "en": "Cannot strike now, the guardian is locked in combat with another runner!",
        "fr": "Attaque impossible, la gardienne est en duel avec un autre fuyard !",
        "es": "¡No puedes atacar ahora, la guardiana está en combate con otro fugitivo!",
    },
    "err_friendly_fire": {
        "ar": "لا يمكنك مهاجمة هارب مثلك، هجومك للحارسة فقط!",
        "en": "No friendly fire! You can only attack the guardian.",
        "fr": "Pas de tir allié ! Attaquez uniquement la gardienne.",
        "es": "¡Sin fuego amigo! Solo puedes atacar a la guardiana.",
    },
    "err_move_in_plane": {
        "ar": "لا يمكنك التحرك أثناء الإنزال الجوي، اقفز من الطائرة أولاً!",
        "en": "Cannot move during airborne drop! Jump from the plane first.",
        "fr": "Déplacement bloqué en avion ! Sautez d'abord.",
        "es": "¡No puedes moverte en el avión! Salta primero.",
    },
    "err_plane_drop_ended": {
        "ar": "انتهت مهلة النزول من الطائرة.",
        "en": "Plane drop window has ended.",
        "fr": "Le délai de saut est expiré.",
        "es": "El tiempo de salto ha terminado.",
    },
    "err_game_not_ready": {
        "ar": "المباراة ليست جاهزة بعد، يجب وجود حارس وهارب حي.",
        "en": "Match not ready yet; a guardian and active runner are required.",
        "fr": "Partie non prête, il faut une gardienne et un fuyard actif.",
        "es": "La partida aún no está lista, falta guardiana o fugitivo.",
    },
    "err_player_eliminated": {
        "ar": "تم إقصاؤك من المواجهة ولا يمكنك تنفيذ هذا الفعل.",
        "en": "You have been eliminated and cannot perform this action.",
        "fr": "Vous êtes éliminé et ne pouvez plus agir.",
        "es": "Has sido eliminado y no puedes realizar esa acción.",
    },
    "err_self_rescue": {
        "ar": "لا يمكنك إنقاذ نفسك بهذه البطاقة.",
        "en": "You cannot rescue yourself with that card.",
        "fr": "Impossible de vous secourir vous-même.",
        "es": "No puedes rescatarte a ti mismo.",
    },
    "err_not_allowed": {
        "ar": "هذا الفعل غير متاح لك في هذه اللحظة.",
        "en": "This action is not allowed right now.",
        "fr": "Cette action n'est pas autorisée maintenant.",
        "es": "Esta acción no está permitida ahora mismo.",
    },
    "err_encounter_busy": {
        "ar": "المواجهة محجوزة لهارب آخر الآن.",
        "en": "The encounter is already claimed by another runner.",
        "fr": "Le face-à-face est réservé par un autre fuyard.",
        "es": "El duelo está reservado por otro fugitivo.",
    },
    "err_guardian_unavailable": {
        "ar": "الحارسة غير متاحة في الميدان الآن.",
        "en": "The guardian is unavailable right now.",
        "fr": "La gardienne est indisponible pour l'instant.",
        "es": "La guardiana no está disponible ahora.",
    },
    "err_no_attack_target": {
        "ar": "لا يوجد هدف متاح للهجوم الآن.",
        "en": "No valid target available to attack.",
        "fr": "Aucune cible disponible pour l'attaque.",
        "es": "No hay objetivo disponible para atacar.",
    },
    "err_airdrop_taken": {
        "ar": "سبقك لاعب آخر واستولى على صندوق الإمداد!",
        "en": "Someone beat you to the supply crate!",
        "fr": "Un autre joueur a raflé la caisse avant vous !",
        "es": "¡Otro jugador se llevó el suministro antes!",
    },
    "err_no_active_airdrop": {
        "ar": "لا يوجد صندوق إمداد نشط حالياً.",
        "en": "No supply crate is currently active.",
        "fr": "Aucune caisse de ravitaillement active.",
        "es": "No hay ninguna caja de suministro activa.",
    },
    "err_generic": {
        "ar": "تعذر تنفيذ هذا الطلب حالياً.",
        "en": "Unable to complete that action right now.",
        "fr": "Action impossible pour le moment.",
        "es": "No se pudo completar esa acción ahora.",
    },
}

# Add numbers 0..60 cleanly for seamless audio stitching across distances, phases, strikes, timers
for n in range(61):
    PHRASES[f"num_{n}"] = {
        "ar": str(n),
        "en": str(n),
        "fr": str(n),
        "es": str(n),
    }


def extract_cues_from_dart() -> set[str]:
    text = VOICE_PACK_DART.read_text(encoding="utf-8")
    # Remove server event switch case labels, comparisons, & data['...'] lookups first.
    cleaned = re.sub(r"\bcase\s+'[^']+'\s*:", "", text)
    cleaned = re.sub(r"==\s*'[^']+'", "", cleaned)
    cleaned = re.sub(r"data\['[^']+'\]", "", cleaned)
    quoted = set(re.findall(r"'([a-z0-9_]+)'", cleaned))
    cue_prefixes = (
        "role_",
        "wait_",
        "mode_",
        "match_",
        "wall_",
        "already_",
        "cooldown_",
        "attack_",
        "no_",
        "effect_",
        "card_",
        "out_",
        "engagement_",
        "claim_",
        "airdrop_",
        "solo_",
        "hold_",
        "guardian_",
        "status_",
        "turn_",
        "plane_",
        "phase_",
        "engage_",
        "runner_",
        "rescue_",
        "invis_",
        "speed_",
        "player_",
        "gesture_",
        "hint_",
        "reward_",
        "region_",
        "prox_",
        "unit_",
        "err_",
        "result_",
    )
    # Exclude non-cue key strings/prefixes cleanly
    return {
        q
        for q in quoted
        if q.startswith(cue_prefixes) and q not in {"unit_", "reward_", "region_"}
    }


def synthesize_clip(
    api_key: str,
    voice_id: str,
    model_id: str,
    text: str,
    lang: str,
    raw_mp3_path: Path,
) -> None:
    url = f"https://api.elevenlabs.io/v1/text-to-speech/{voice_id}?output_format=mp3_22050_32"
    payload = json.dumps(
        {
            "text": text,
            "model_id": model_id,
            "language_code": lang,
            "voice_settings": {
                "stability": 0.45,
                "similarity_boost": 0.78,
                "style": 0.35,
                "use_speaker_boost": True,
            },
        },
        ensure_ascii=False,
    ).encode("utf-8")
    req = urllib.request.Request(
        url,
        data=payload,
        headers={
            "xi-api-key": api_key,
            "Content-Type": "application/json",
            "Accept": "audio/mpeg",
        },
        method="POST",
    )
    with urllib.request.urlopen(req, timeout=30) as resp:
        raw_mp3_path.write_bytes(resp.read())


def normalize_with_ffmpeg(src: Path, dst: Path) -> None:
    cmd = [
        "ffmpeg",
        "-y",
        "-loglevel",
        "error",
        "-i",
        str(src),
        "-af",
        "silenceremove=start_periods=1:start_threshold=-45dB:stop_periods=-1:stop_threshold=-45dB:stop_duration=0.04,loudnorm=I=-20:TP=-1.5:LRA=7",
        "-ac",
        "1",
        "-ar",
        "24000",
        "-b:a",
        "48k",
        str(dst),
    ]
    subprocess.run(cmd, check=True)


def main() -> int:
    parser = argparse.ArgumentParser(description="Generate Dark Island ElevenLabs AI voices.")
    parser.add_argument("--dry-run", action="store_true", help="Validate manifest without API calls")
    parser.add_argument("--langs", default="ar,en,fr,es", help="Comma-separated languages")
    parser.add_argument("--voice-id", help="Voice ID override for all languages")
    parser.add_argument("--voice-ar", help="Voice ID for Arabic")
    parser.add_argument("--voice-en", help="Voice ID for English")
    parser.add_argument("--voice-fr", help="Voice ID for French")
    parser.add_argument("--voice-es", help="Voice ID for Spanish")
    parser.add_argument("--model", default="eleven_multilingual_v2", help="ElevenLabs model ID")
    parser.add_argument("--force", action="store_true", help="Overwrite existing MP3 clips")
    parser.add_argument("--no-ffmpeg", action="store_true", help="Write direct ElevenLabs MP3 without ffmpeg processing")
    args = parser.parse_args()

    dart_cues = extract_cues_from_dart()
    script_cues = set(PHRASES.keys())
    missing_in_script = sorted(dart_cues - script_cues)
    if missing_in_script:
        print(f"ERROR: Cues referenced in Dart but missing from generator: {missing_in_script}", file=sys.stderr)
        return 1

    langs = [x.strip().lower() for x in args.langs.split(",") if x.strip()]
    for lang in langs:
        if lang not in DEFAULT_VOICE_IDS:
            print(f"ERROR: Unsupported language '{lang}'", file=sys.stderr)
            return 1
        for cue, mapping in PHRASES.items():
            if lang not in mapping or not mapping[lang].strip():
                print(f"ERROR: Missing '{lang}' text for cue '{cue}'", file=sys.stderr)
                return 1

    print(
        f"Manifest verified: {len(PHRASES)} cues x {len(langs)} languages = "
        f"{len(PHRASES) * len(langs)} clips (Dart parity OK)."
    )
    if args.dry_run:
        return 0

    api_key = os.environ.get("ELEVENLABS_API_KEY", "").strip()
    if not api_key:
        print("ERROR: Set ELEVENLABS_API_KEY in environment before generating.", file=sys.stderr)
        return 1

    has_ffmpeg = False if args.no_ffmpeg else shutil.which("ffmpeg") is not None
    if not args.no_ffmpeg and not has_ffmpeg:
        print("WARN: ffmpeg not found on PATH; saving raw ElevenLabs MP3s.")

    voice_map = dict(DEFAULT_VOICE_IDS)
    if args.voice_id:
        for l in voice_map:
            voice_map[l] = args.voice_id
    for l, override in [("ar", args.voice_ar), ("en", args.voice_en), ("fr", args.voice_fr), ("es", args.voice_es)]:
        if override:
            voice_map[l] = override

    total = len(PHRASES) * len(langs)
    done = 0
    with tempfile.TemporaryDirectory() as tmpdir:
        tmp_path = Path(tmpdir)
        for lang in langs:
            out_dir = OUT_BASE / lang
            out_dir.mkdir(parents=True, exist_ok=True)
            voice_id = voice_map[lang]
            for cue, mapping in PHRASES.items():
                done += 1
                target = out_dir / f"di_voice_{cue}.mp3"
                if target.exists() and not args.force:
                    continue
                raw_file = tmp_path / f"{lang}_{cue}.raw.mp3"
                try:
                    synthesize_clip(api_key, voice_id, args.model, mapping[lang], lang, raw_file)
                    if has_ffmpeg:
                        normalize_with_ffmpeg(raw_file, target)
                    else:
                        shutil.copyfile(raw_file, target)
                    print(f"[{done}/{total}] {lang}/di_voice_{cue}.mp3 OK")
                except urllib.error.HTTPError as err:
                    body = err.read().decode("utf-8", errors="ignore")
                    print(f"ERROR [{lang}/{cue}] HTTP {err.code}: {body}", file=sys.stderr)
                    return 1
                time.sleep(0.08)
    print("Done! Run 'node tool/check_orphan_audio_assets.mjs' and rebuild APK.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
