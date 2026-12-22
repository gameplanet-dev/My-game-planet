/// مرجع مقاطع التعليق الصوتي للذكاء الاصطناعي (ElevenLabs) الخاصة بجزيرة الظلام فقط.
///
/// تُشغَّل هذه المقاطع تلقائياً **فقط عندما يكون قارئ الشاشة متوقفاً**، بصياغات
/// معلّق طبيعية تخاطب الأدوار («الحارس» / «الهارب») دون ذكر أسماء المستخدمين،
/// وتُركَّب المسافات والأرقام ومناطق الجزيرة بالتتابع. وعند تشغيل قارئ الشاشة
/// يظل النطق عبر القناة الافتراضية بالأسماء كاملة، كما يسقط النظام إلى `FlutterTts`
/// تلقائياً إذا لم تتوافر ملفات الحزمة الصوتية على القرص.
class DarkIslandVoicePack {
  const DarkIslandVoicePack._();

  static const Set<String> supportedLanguages = <String>{'ar', 'en', 'fr', 'es'};
  static const String filePrefix = 'di_voice_';

  static String normalizeLanguage(String? languageCode) {
    final normalized = (languageCode ?? 'ar').trim().toLowerCase();
    if (normalized.startsWith('en')) return 'en';
    if (normalized.startsWith('fr')) return 'fr';
    if (normalized.startsWith('es')) return 'es';
    return 'ar';
  }

  /// يحوّل قائمة معرفات المقاطع إلى مسارات الأصول الفعلية داخل `assets/audio/games/dark-island/`.
  ///
  /// وجود المجلد والسابقة الثابتة `di_voice_` يحفظ سلامة التحقق التلقائي للأصول
  /// (`check_orphan_audio_assets.mjs`) عبر اللغات الأربع.
  static List<String> assetPathsFor(String languageCode, List<String> cues) {
    final lang = normalizeLanguage(languageCode);
    return cues
        .map(
          (cue) =>
              'assets/audio/games/dark-island/voices/$lang/di_voice_$cue.mp3',
        )
        .toList(growable: false);
  }

  static String? regionCue(String? region) => switch (region) {
    'north' => 'region_north',
    'south' => 'region_south',
    'east' => 'region_east',
    'west' => 'region_west',
    'center' => 'region_center',
    _ => null,
  };

  static String? numberCue(int value) {
    if (value < 0 || value > 60) return null;
    return 'num_$value';
  }

  static List<String>? positionCues(String? region, int? distance) {
    final rCue = regionCue(region);
    if (rCue == null) return null;
    if (distance == null) return <String>[rCue];
    final dCue = numberCue(distance);
    if (dCue == null) return null;
    return <String>[rCue, dCue, 'unit_meters'];
  }

  static String rewardCue(String? reward) => switch (reward) {
    'attack' => 'reward_attack',
    'speed' => 'reward_speed',
    'invisibility' => 'reward_invisibility',
    'health' => 'reward_health',
    _ => 'reward_extra',
  };

  /// تحويل مفاتيح الرسائل الثابتة (أخطاء، تبديل وضع، أدوار، تعليمات) إلى معرف المقطع الصوتي.
  static List<String>? cuesForStaticKey(String key) => switch (key) {
    'أنت متفرج ولا تشارك في اللعب' => const ['role_spectator'],
    'انتظر بدء المباراة واختيار الحارس' => const ['wait_match_start'],
    'تم تفعيل وضع الدفاع' => const ['mode_defense'],
    'تم تفعيل وضع الهجوم' => const ['mode_attack'],
    'تم إيقاف اللعبة مؤقتاً من قبل المالك' ||
    'المباراة موقوفة مؤقتاً؛ انتظر استئناف مالك الغرفة' => const ['match_paused'],
    'تم استئناف اللعبة' => const ['match_resumed'],
    'تم إنهاء المباراة' || 'انتهت المباراة' => const ['match_stopped'],
    'مبروك الفوز' => const ['result_win'],
    'حظ موفق في المرة القادمة' => const ['result_loss'],
    'تواجه الأمام الآن' => const ['turn_forward'],
    'تواجه الخلف الآن' => const ['turn_backward'],
    'حاجز أمامك' || 'خلف الجدار، غير مسموح' => const ['wall_collision'],
    'أنت في بداية المسار' => const ['already_at_start'],
    'أنت في نهاية المسار' => const ['already_at_end'],
    'يرجى الانتظار قليلاً قبل الهجوم التالي' => const ['cooldown_locked'],
    'انتظر ثانيتين' ||
    'انتظر ثانيتين ثم اهجم' ||
    'انتظر ثانيتين ثم اهجم مجددًا' => const ['attack_wait_2s'],
    'انتظر ثانية' || 'انتظر ثانية ثم اهجم' => const ['attack_wait_1s'],
    'اهجم الآن' => const ['attack_ready_now'],
    'نفدت بطاقات الهجوم في هذه المرحلة' => const ['no_attack_cards'],
    'نفدت بطاقات السرعة' => const ['no_speed_cards'],
    'نفدت بطاقات الاختفاء' => const ['no_invis_cards'],
    'نفدت بطاقات الإنقاذ' => const ['no_rescue_cards'],
    'هذا التأثير مفعل لديك بالفعل' => const ['effect_already_active'],
    'هذه البطاقة غير متاحة في هذه المرحلة' ||
    'لا توجد بطاقة متاحة' => const ['card_not_available'],
    'الحارسة في منطقة أخرى — انتقل إلى منطقتها أولًا ثم اهجم' => const ['err_wrong_region'],
    'التفت نحو الهدف — تحرّك خطوة في اتجاهه ثم اهجم' ||
    'التفت نحوها — تحرّك خطوة في اتجاهها ثم اهجم' => const ['err_wrong_direction'],
    'الهدف بعيد عنك — اقترب حتى عشرة أمتار ثم اهجم' ||
    'الحارسة بعيدة عنك — اقترب حتى عشرة أمتار ثم اهجم' => const ['err_target_far'],
    'لا يمكنك مهاجمة الحارسة الآن، إنها في اشتباك مع هارب' => const ['err_guardian_engaged'],
    'لا يمكنك مهاجمة هارب آخر، يمكنك مهاجمة الحارسة فقط' => const ['err_friendly_fire'],
    'لا يمكن التحرك أثناء مرحلة الهبوط من الطائرة' => const ['err_move_in_plane'],
    'انتهت مهلة النزول من الطائرة' => const ['err_plane_drop_ended'],
    'اللعبة غير جاهزة، يجب وجود حارس وهارب حي' => const ['err_game_not_ready'],
    'تم إقصاؤك ولا يمكنك تنفيذ هذا الفعل' => const ['err_player_eliminated'],
    'لا يمكنك إنقاذ نفسك' => const ['err_self_rescue'],
    'هذا الفعل غير متاح لك الآن' => const ['err_not_allowed'],
    'المواجهة محجوزة لهارب آخر' => const ['err_encounter_busy'],
    'الحارسة غير متاحة الآن' => const ['err_guardian_unavailable'],
    'لا يوجد هدف للهجوم' => const ['err_no_attack_target'],
    'سبقك لاعب آخر واستولى على محتوى الإمداد' => const ['err_airdrop_taken'],
    'لا يوجد صندوق إمداد متاح حالياً' => const ['err_no_active_airdrop'],
    'تمت إعادة بطاقة الهجوم، الحارسة خارج المدى أو الاتجاه' ||
    'الهدف خارج المدى أو الاتجاه، أعد المحاولة' ||
    'الهدف غير متاح أو خارج المدى' => const ['out_of_range'],
    'وضع الدفاع معطل أثناء الاشتباك' => const ['engagement_disabled'],
    'الهدف غير مشتبك حالياً' => const ['no_rescue_target'],
    'شروط حجز المواجهة غير مكتملة' ||
    'لا يمكن حجز المواجهة الآن' => const ['claim_encounter_fail'],
    'أنت بعيد عن صندوق الإمداد' => const ['airdrop_too_far'],
    'تم حجز المواجهة' => const ['claim_encounter_ok'],
    'تحرّر حجز المواجهة' => const ['claim_encounter_free'],
    'لا يوجد هارب مشتَبك يحتاج إلى الإنقاذ' => const ['no_rescue_target'],
    'بطاقة الإنقاذ تُنقذ هارباً آخر، ولا يوجد معك هارب آخر. بطاقة الاختفاء تظهر في المرحلة الرابعة' ||
    'أنت الهارب الوحيد في هذه المرحلة' => const ['solo_runner_no_allies'],
    'لا يوجد تأثير مفعّل حالياً' => const ['no_active_effect'],
    'اضغط مطولاً لفتح صندوق الإمداد' => const ['hold_for_airdrop'],
    'صندوق الإمداد أمامك! اضغط مطولاً لفك القفل' => const ['airdrop_near_hint'],
    'الحارسة مختفية' => const ['guardian_hidden_radar'],
    'الحارس يبتعد' => const ['guardian_away_silent'],
    'لا يوجد هاربون' => const ['no_companions_alive'],
    'أنت حارس الجزيرة، بانتظار هبوط الهاربين على الجزيرة...' => const ['plane_welcome_guardian'],
    'تم الهبوط بنجاح! بانتظار اكتمال هبوط باقي الهاربين...' ||
    'سبق أن نزلت من الطائرة؛ انتظر بقية الهاربين' => const ['plane_waiting_allies'],
    'لقد وصلت إلى الجزيرة، يرجى النزول من الطائرة خلال {seconds} ثوانٍ' ||
    'اسحب للأسفل أو انقر مرتين للنزول من الطائرة' => const ['plane_welcome_runner'],
    'اكتمل الإنزال الجوي، بدأت المطاردة!' => const ['plane_all_landed'],
    'الهجوم متاح الآن' => const ['attack_available'],
    'هُزمت حارسة الظلام' => const ['guardian_defeated'],
    'انفك الاشتباك' || 'انتهى الاشتباك' => const ['engage_end'],
    'انتهت صلاحية صندوق الإمداد واختفى' => const ['airdrop_expired'],
    'تم تفعيل الاختفاء، المدة دقيقة واحدة' => const ['invis_self'],
    'تم تفعيل زيادة السرعة، المدة دقيقتان' => const ['speed_self'],
    'انتهى تأثير الاختفاء، أصبحت مرئياً الآن' ||
    'انتهى اختفاؤك، عدت مرئياً' => const ['invis_end_self'],
    'انتهى تأثير زيادة السرعة' ||
    'انتهت زيادة سرعتك، عادت حركتك عادية' => const ['speed_end_self'],
    'تم إنقاذك ونقلك إلى المنطقة الآمنة' ||
    'تم الإنقاذ، انتقلت إلى المنطقة الآمنة' => const ['rescue_self'],
    'تأهلت إلى المرحلة الخامسة النهائية!' => const ['phase_final_runner'],
    'بدأت المرحلة الخامسة النهائية!' => const ['phase_final_start'],
    'لم تنزل من الطائرة في الوقت المحدد! لقد سقطت الطائرة وخسرت المباراة.' => const ['plane_crash_self'],
    'تم إقصاؤك من المباراة، لقد خسرت' => const ['runner_eliminated_self'],
    'توقّفت المباراة' => const ['match_paused'],
    'انتهت المباراة، تم إعلان الفائز' => const ['match_stopped'],
    'المتفرج لا يمكنه فتح الإمداد' => const ['role_spectator'],
    'لم تبدأ اللعبة بعد؛ انتظر اختيار الحارس من مالك الغرفة' => const ['wait_match_start'],
    'تعذر تنفيذ العملية' ||
    'تعذر تنفيذ الطلب بسبب خطأ داخلي؛ أعد المحاولة' => const ['err_generic'],
    'إصبع واحد: أعلى وأسفل ويسار حسب الوضع، ويمين لتبديل الدفاع والهجوم. إصبعان: أعلى للرادار، أسفل للرفاق أو التأثير، يسار لعكس الاتجاه، يمين لحجز المواجهة أو وقت التأثير. نقر مرتين لقراءة الحالة، وضغط مطول لفتح صندوق الإمداد عند الاقتراب.' => const ['gesture_help_all'],
    _ => null,
  };

  /// تحويل أحداث الخادم إلى تعليق صوتي سينمائي يذكر «الحارس» و«الهارب» بدل أسماء اللاعبين.
  static List<String>? cuesForEvent({
    required String eventName,
    required Map<String, dynamic> data,
    required String currentUserId,
    required String? currentRole,
    String? guardianUserId,
  }) {
    final eventUserId = data['userId'] as String?;
    switch (eventName) {
      case 'started':
        return currentRole == 'guardian'
            ? const ['plane_welcome_guardian']
            : currentRole == 'runner'
                ? const ['plane_welcome_runner']
                : null;
      case 'game_paused':
        return const ['match_paused'];
      case 'game_resumed':
        return const ['match_resumed'];
      case 'game_stopped':
        return const ['match_stopped'];
      case 'runner_jumped':
        if (eventUserId == currentUserId) {
          final pos = positionCues(
            data['region'] as String?,
            (data['distance'] as num?)?.toInt(),
          );
          return pos != null ? <String>['plane_jumped_self', ...pos] : const ['plane_jumped_self'];
        }
        return const ['plane_runner_jumped'];
      case 'plane_drop_ended':
        return const ['plane_all_landed'];
      case 'player_disconnected':
        if (eventUserId == null || eventUserId == currentUserId) return null;
        return const ['player_disconnected'];
      case 'member_reconnected':
        if (eventUserId == null || eventUserId == currentUserId) return null;
        return const ['player_reconnected'];
      case 'region_changed':
        if (eventUserId != currentUserId) return null;
        return positionCues(
          data['region'] as String?,
          (data['distance'] as num?)?.toInt(),
        );
      case 'moved':
        if (eventUserId != currentUserId) return null;
        return positionCues(
          data['region'] as String?,
          (data['distance'] as num?)?.toInt(),
        );
      case 'turned':
        if (eventUserId != currentUserId) return null;
        return data['direction'] == 'backward'
            ? const ['turn_backward']
            : const ['turn_forward'];
      case 'wall_collision':
        return const ['wall_collision'];
      case 'runner_attack_launched':
        final attackerId = data['attackerId'] as String?;
        return attackerId == currentUserId
            ? const ['runner_attack_hit_self']
            : const ['runner_attack_hit_other'];
      case 'guardian_attack_launched':
        final targetId = (data['runnerId'] ?? data['targetId']) as String?;
        if (currentRole == 'guardian' || data['guardianId'] == currentUserId) {
          return const ['guardian_attack_hit_other'];
        }
        return targetId == currentUserId
            ? const ['guardian_attack_hit_self']
            : const ['guardian_attack_hit_other'];
      case 'guardian_damaged':
        final strikes = (data['remaining'] as num?)?.toInt() ??
            (data['remainingHealth'] as num?)?.toInt();
        final sCue = strikes != null ? numberCue(strikes) : null;
        return sCue != null
            ? <String>[sCue, 'unit_strikes_left_guardian']
            : const ['runner_attack_hit_other'];
      case 'runner_struck':
        final targetId = data['runnerId'] as String?;
        final strike = (data['strike'] as num?)?.toInt();
        final sCue = strike != null ? numberCue(strike) : null;
        if (targetId == null || targetId == currentUserId) {
          return sCue != null
              ? <String>['unit_strike_num_prefix', sCue, 'runner_struck_self_next']
              : const ['guardian_attack_hit_self'];
        }
        return sCue != null
            ? <String>['runner_struck_other_prefix', sCue]
            : const ['guardian_attack_hit_other'];
      case 'runner_struck_by_guardian':
        final targetId = data['runnerId'] as String?;
        final strikes = (data['remainingHealth'] as num?)?.toInt();
        final sCue = strikes != null ? numberCue(strikes) : null;
        if (targetId == currentUserId) {
          return sCue != null
              ? <String>['guardian_attack_hit_self', sCue, 'unit_strikes_left_self']
              : const ['guardian_attack_hit_self'];
        }
        return const ['guardian_attack_hit_other'];
      case 'engagement_started':
        final runnerId = data['runnerId'] as String?;
        if (runnerId == null || runnerId == currentUserId) {
          return const ['engage_start_runner'];
        }
        if (currentRole == 'guardian' || guardianUserId == currentUserId) {
          return const ['engage_start_guardian'];
        }
        return const ['engage_start_other'];
      case 'engagement_ended':
        final reason = data['reason'] as String?;
        final runnerId = data['runnerId'] as String?;
        if (reason == 'counterattack') {
          if (runnerId == currentUserId) return const ['engage_break_runner'];
          if (currentRole == 'guardian' || guardianUserId == currentUserId) {
            return const ['engage_break_guardian'];
          }
          return const ['engage_break_other'];
        }
        return const ['engage_end'];
      case 'guardian_proximity':
        final kind = data['kind'] as String?;
        final band = (data['band'] as num?)?.toInt();
        if (kind == 'retreat') {
          if (band == 5 || band == 8 || band == 10) {
            return <String>['prox_retreat_$band'];
          }
          return const ['guardian_away_silent'];
        }
        if (band == 5 || band == 8 || band == 10) {
          return <String>['prox_approach_$band'];
        }
        return null;
      case 'runner_rescued':
        final targetUserId = data['targetUserId'] as String?;
        final rescuerId = data['rescuerId'] as String?;
        if (targetUserId == null || targetUserId == currentUserId) {
          return const ['rescue_self'];
        }
        if (rescuerId == currentUserId) return const ['rescue_by_self'];
        return const ['rescue_other'];
      case 'invisibility_activated':
        return (eventUserId == null || eventUserId == currentUserId)
            ? const ['invis_self']
            : const ['invis_other'];
      case 'invisibility_expired':
        return (eventUserId == null || eventUserId == currentUserId)
            ? const ['invis_end_self']
            : const ['invis_end_other'];
      case 'speed_activated':
        return (eventUserId == null || eventUserId == currentUserId)
            ? const ['speed_self']
            : const ['speed_other'];
      case 'speed_expired':
        return (eventUserId == null || eventUserId == currentUserId)
            ? const ['speed_end_self']
            : const ['speed_end_other'];
      case 'phase_started':
        final phase = (data['phase'] as num?)?.toInt();
        final pCue = phase != null ? numberCue(phase) : null;
        return pCue != null
            ? <String>['unit_phase_prefix', pCue, 'phase_new_guardian']
            : const ['phase_new_guardian'];
      case 'guardian_defeated':
        return const ['guardian_defeated'];
      case 'finalist_qualified':
        final finalistId = data['finalistId'] as String?;
        return finalistId == currentUserId
            ? const ['phase_final_runner']
            : const ['phase_final_other'];
      case 'final_start':
        return const ['phase_final_start'];
      case 'runner_defeated':
        final runnerId = data['runnerId'] as String?;
        if (data['reason'] == 'plane_crash') {
          return runnerId == currentUserId
              ? const ['plane_crash_self']
              : const ['plane_runner_crashed'];
        }
        return runnerId == currentUserId
            ? const ['runner_eliminated_self']
            : const ['runner_eliminated_other'];
      case 'match_won':
        final winnerRole = data['winnerRole'] as String?;
        return winnerRole == 'guardian'
            ? const ['match_won_guardian']
            : const ['match_won_runners'];
      case 'encounter_claimed':
        return const ['claim_encounter_ok'];
      case 'encounter_released':
        return const ['claim_encounter_free'];
      case 'attack_available':
        return currentRole == 'runner' ? const ['attack_available'] : null;
      case 'airdrop_spawned':
        final rCue = regionCue(data['region'] as String?);
        return rCue != null
            ? <String>['airdrop_spawned', rCue]
            : const ['airdrop_spawned'];
      case 'airdrop_claimed':
        final whoCue = data['role'] == 'guardian'
            ? 'airdrop_claimed_guardian'
            : 'airdrop_claimed_runner';
        return <String>[whoCue, rewardCue(data['reward'] as String?)];
      case 'airdrop_expired':
        return const ['airdrop_expired'];
      case 'guardian_query_result':
        if (data['hidden'] == true) return const ['guardian_hidden_radar'];
        final pos = positionCues(
          data['region'] as String?,
          (data['distance'] as num?)?.toInt(),
        );
        return pos != null ? <String>['unit_radar_guardian_is_in', ...pos] : null;
      case 'runners_query_result':
        final runners = (data['runners'] as List? ?? const []).cast<Map>();
        if (runners.isEmpty) return const ['no_companions_alive'];
        final stitched = <String>[];
        for (final runner in runners) {
          final pos = positionCues(
            runner['region'] as String?,
            (runner['distance'] as num?)?.toInt(),
          );
          if (pos == null) return null;
          stitched
            ..add('unit_radar_runner_in')
            ..addAll(pos);
        }
        return stitched;
      case 'effect_time_result':
        final ms = (data['remainingMs'] as num?)?.toInt() ?? 0;
        final totalSecs = (ms / 1000).ceil().clamp(0, 120);
        final mins = totalSecs ~/ 60;
        final secs = totalSecs % 60;
        final mCue = numberCue(mins);
        final sCue = numberCue(secs);
        if (sCue == null) return null;
        if (mins > 0 && mCue != null) {
          return <String>[mCue, 'unit_minutes_left', sCue, 'unit_seconds_left'];
        }
        return <String>[sCue, 'unit_seconds_left'];
      default:
        return null;
    }
  }

  /// تلميحات الوضع بالصوت البشري عند التبديل بين الدفاع والهجوم.
  static List<String> cuesForModeHint({
    required String mode,
    required String? role,
    required int phase,
    required int runnerCount,
  }) {
    if (mode == 'defense') return const ['hint_defense_full'];
    if (role == 'guardian') return const ['hint_attack_guardian'];
    if (phase >= 4) return const ['hint_attack_stealth'];
    if (runnerCount > 1) return const ['hint_attack_rescue'];
    return const ['hint_attack_basic'];
  }

  static List<String> cuesForStatusSummary({
    required int phase,
    required String mode,
    required String? region,
    required int? distance,
    required String? direction,
    required int guardianHealth,
    required int? runnerHealth,
    required bool speedActive,
    required bool invisibilityActive,
    required bool airdropNear,
  }) {
    final cues = <String>[];
    final pCue = numberCue(phase);
    if (pCue != null) {
      cues
        ..add('unit_phase_prefix')
        ..add(pCue);
    }
    cues.add(mode == 'attack' ? 'mode_attack' : 'mode_defense');
    final pos = positionCues(region, distance);
    if (pos != null) cues.addAll(pos);
    cues.add(direction == 'backward' ? 'turn_backward' : 'turn_forward');
    final gCue = numberCue(guardianHealth);
    if (gCue != null) {
      cues
        ..add(gCue)
        ..add('unit_strikes_left_guardian');
    }
    if (runnerHealth != null) {
      final rCue = numberCue(runnerHealth);
      if (rCue != null) {
        cues
          ..add(rCue)
          ..add('unit_strikes_left_self');
      }
    }
    if (speedActive) cues.add('status_effect_speed');
    if (invisibilityActive) cues.add('status_effect_invis');
    if (airdropNear) cues.add('airdrop_near_hint');
    return cues;
  }
}
