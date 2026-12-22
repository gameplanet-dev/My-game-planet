part of 'game_panel.dart';

class DarkIslandAudioController {
  DarkIslandAudioController(this._service);

  static const _assetPrefix = 'assets/audio/games/dark-island/';
  final AudioFeedbackService _service;

  Future<void> start() => _service.startImportedGameLoop(
    '${_assetPrefix}island_ocean_night_background.mp3',
    relativeVolume: 0.68,
  );

  Future<void> onSnapshot(DarkIslandSnapshot snapshot) {
    if (!snapshot.started || snapshot.paused || snapshot.winnerId != null) {
      unawaited(stopAirdropTicking());
      return _service.stopImportedGameLoop();
    }
    // **الإنزال الجوي يملك الخانة وحدها.** و`region` هنا `null` للهارب الذي لم
    // يقفز بعد، فلو لم يُفحص الإنزال أولاً لسقط على الأجواء الافتراضية — وهي
    // عطل «أجواء غابة الشرق في الطائرة». والفرع هنا **قبل** أي قراءة للمنطقة.
    final planeDropActive = snapshot.planeDrop?.active == true;
    final fileName = darkIslandAmbienceAsset(
      phase: snapshot.phase,
      region: snapshot.region,
      planeDropActive: planeDropActive,
    );
    return _service.startImportedGameLoop(
      '$_assetPrefix$fileName',
      // **ويُمرَّر اسم المقطع لا رقم المرحلة وحده.** القيمة الثابتة (٠٫٢٢)
      // تجاهلت أن مقاطع اللعبة متباعدة بـ١٧ ديسيبل: `island_rocks_west_loop`
      // عند ‎−34.0‎ LUFS و`island_stage5_final_loop` عند ‎−16.8‎ — أي أن ثلاث
      // مناطق من المرحلة الأولى لا تُسمع تقريباً والمراحل الأخيرة تغرق السمع.
      // والدالة تعاير كل مقطع إلى هدف واحد. وانظر التفصيل في `panel_rules.dart`.
      relativeVolume: darkIslandAmbienceVolume(
        phase: snapshot.phase,
        planeDropActive: planeDropActive,
        asset: fileName,
      ),
    );
  }

  Future<void> dispose() => Future.wait([
    _service.stopImportedGameLoop(),
    _service.stopImportedGameEffects(),
  ]);

  /// **وتغيير الوضع على طبقة الواجهة (ع١٤):** هو فعلٌ بيد اللاعب لا حدثٌ في
  /// المباراة، فلا يجوز أن يقطع صوت قتال جارٍ.
  Future<void> onModeChanged(String mode) => _play(
    'island_ui_click.wav',
    volume: 0.85,
    speed: mode == 'attack' ? 1.2 : 0.88,
    layer: ImportedGameAudioLayer.ui,
  );

  Future<void> onQuery() => _play(
    'island_ui_click.wav',
    volume: 0.72,
    layer: ImportedGameAudioLayer.ui,
  );

  Future<void> onRescueStart() => _play(
    'rescue_start.wav',
    volume: 0.90,
    layer: ImportedGameAudioLayer.ui,
  );

  Future<void> onError(String messageKey, {String? role}) {
    final asset = switch (messageKey) {
      'connection_error' || 'connection_restore_required' => null,
      'wall_collision' => darkIslandWallCollisionAsset(role),
      'friendly_fire_disabled' => 'friendly_fire_reject.wav',
      'rescue_unavailable' ||
      'self_rescue_rejected' ||
      'no_rescue_target' ||
      'rescue_out_of_range' => 'rescue_reject.wav',
      'encounter_claimed' ||
      'encounter_conditions_failed' ||
      'encounter_not_available' ||
      'guardian_engaged' ||
      'engagement_disables_defense' => 'encounter_reject.wav',
      'attack_out_of_range' ||
      'attack_wrong_region' ||
      'attack_wrong_direction' ||
      'one_attack_locked' =>
        role == 'guardian'
            ? 'guardian_attack_reject.wav'
            : 'runner_attack_reject.wav',
      'out_of_cards' ||
      'card_not_available' ||
      'invalid_move' ||
      'invalid_distance' ||
      'unknown_card' ||
      'invalid_join' ||
      'no_active_airdrop' ||
      'airdrop_out_of_range' ||
      'spectator_cannot_claim' ||
      'not_allowed' => 'invalid_action.wav',
      'airdrop_already_claimed' => 'airdrop_empty.wav',
      _ => 'island_warning_alarm.wav',
    };
    if (asset == null) return Future<void>.value();
    // **الرفض على طبقة الواجهة (ع١٤):** الرفض يخصّ فعل اللاعب المرفوض، ولا
    // يجوز أن يقطع صوت ضربة وقعت في اللحظة نفسها — فاللاعب يفقد المعلومتين معاً.
    return _play(asset, layer: ImportedGameAudioLayer.ui);
  }

  /// صوت الفقد. والاختيار نفسه في [darkIslandConnectionAsset] ليُقاس باختبار:
  /// قيمةٌ تُكتب في `_play` لا يمكن فحصها بلا تشغيل صوت حقيقي.
  ///
  /// **والاتصال على طبقة التنبيه (ع١٤):** فهو خبر عن حالة النظام لا فعل لاعب،
  /// ولا صلة له بقتال. وحادثُ اتصالٍ يقطع ضربةً يُخفي معلومة لا تُعوَّض.
  Future<void> onConnectionLost() => _play(
    darkIslandConnectionAsset(connected: false),
    layer: ImportedGameAudioLayer.alert,
  );

  /// صوت الاستعادة. **ويجب أن يختلف عن صوت الفقد** كما نُصّ في د٧.
  Future<void> onConnectionRestored() => _play(
    darkIslandConnectionAsset(connected: true),
    volume: 0.9,
    layer: ImportedGameAudioLayer.alert,
  );

  /// **منارة الإمداد وتكتكته على طبقة التنبيه (ع١٤).** وهي الأكثر تأثّراً
  /// بالقطع لأنها مُتكرّرة: التكتكة تُشغَّل مع كل اقتراب من الصندوق، فلو قطع
  /// كلُّ تكّةٍ سابقتها لسمع اللاعب نقرةً متقطّعة لا تكتكة. ولأنها على طبقة
  /// مستقلة، لا يقطعها نقرٌ ولا رفضٌ، ولا تقطع هي القتال.
  Future<void> playAirdropBeacon({double volume = 0.85}) => _play(
    'airdrop_beacon.wav',
    volume: volume,
    layer: ImportedGameAudioLayer.alert,
  );

  Future<void> playAirdropTicking() => _play(
    'airdrop_unlock_ticking.wav',
    volume: 0.95,
    layer: ImportedGameAudioLayer.alert,
  );

  Future<void> stopAirdropTicking() => _service.stopImportedGameEffect(
    '${_assetPrefix}airdrop_unlock_ticking.wav',
  );

  /// ولا معامل `currentRole` بعد اليوم: كان يُقرأ في شرط صوت الفوز وحده،
  /// وبعد حذف الشرط صار معاملاً لا يُقرأ — فحُذف بدل أن يبقى معاملاً ميتاً
  /// يوهم بأن الصوت ما زال مشروطاً بدور المستمع.
  Future<void> onEvent(
    DarkIslandEvent event, {
    required String currentUserId,
    bool canRunnerAttack = false,
  }) {
    if (event.name == 'started' || event.name == 'game_started') {
      unawaited(_service.play(AppSound.gameStarted));
    }
    final data = event.data;
    final eventUserId = data['userId'] as String?;
    if (event.name == 'guardian_damaged') {
      // **الصوتان على طبقة القتال معاً (ع١٤).** وكانا يُشغَّلان على مشغل واحد
      // فيقطع الثاني الأول — فصوت الإصابة الذي جُعل لهذا الحدث لم يُسمع قطّ.
      // والآن يتراكبان: ضربة + تأثّر، وهما معاً «صوت إصابة» واحد.
      unawaited(_playCombat('runner_attack_hit.wav', volume: 0.95));
      unawaited(_playCombat('guardian_damaged.wav', volume: 0.90));
      return Future<void>.value();
    }
    if (event.name == 'runner_defeated') {
      if (data['reason'] == 'plane_crash') {
        unawaited(_playCombat('island_stone_impact.wav', volume: 0.92));
      } else {
        unawaited(_playCombat('guardian_strike_lethal.wav', volume: 1.0));
      }
      return Future<void>.value();
    }
    if (event.name == 'moved') {
      final stepAsset = _movementAsset(data);
      if (stepAsset == null) return Future<void>.value();
      final double stepVolume;
      if (eventUserId == currentUserId) {
        stepVolume = 0.68;
      } else {
        final serverGain = (data['acousticGain'] as num?)?.toDouble();
        if (serverGain != null) {
          stepVolume = serverGain.clamp(0.12, 0.68).toDouble();
        } else {
          stepVolume = data['sameRegion'] == false ? 0.16 : 0.68;
        }
      }
      return _play(
        stepAsset,
        volume: stepVolume,
        layer: ImportedGameAudioLayer.alert,
      );
    }
    if (event.name == 'turned' && eventUserId == currentUserId) {
      return _play(
        'island_ui_click.wav',
        volume: 0.60,
        speed: data['direction'] == 'forward' ? 1.15 : 0.85,
        layer: ImportedGameAudioLayer.ui,
      );
    }
    final asset = switch (event.name) {
      'runner_jumped' => 'runner_landing.wav',
      'plane_drop_ended' => 'stage_start_stinger.wav',
      // **ولا فرع للجدار هنا.** كان هنا `'wall_collision' => '…'` وهو **ميت
      // تماماً**: الخادم يُرسل الاصطدام بـ`sendError` (النوع `error`) لا
      // بـ`saveAndBroadcast`، ولا اسم `wall_collision` في أي حدث مُذاع. فكان
      // الفرع لا يُنفَّذ قطّ، ويوهم قارئاً أن الصوت يُشغَّل من هنا. والصوت
      // يُشغَّل في `onError` (وهو المسار الحيّ)، وتُختار أُصوله بـ
      // `darkIslandWallCollisionAsset` — وهذا الفرق بين إصلاح يصل وإصلاح
      // يُوضع في مسار لا يمرّ منه أحد.
      'runner_struck' => _strikeAsset(data),
      'runner_attack_launched' => 'runner_attack_launch.wav',
      'guardian_attack_launched' => 'guardian_attack_launch.wav',
      'runner_struck_by_guardian' => 'guardian_attack_hit.wav',
      'guardian_defeated' => 'guardian_defeated.wav',
      'engagement_started' => 'guardian_engagement_3m.wav',
      'engagement_ended' => 'encounter_release.wav',
      // **سلّم الاقتراب: ثلاثة مقاطع كانت على القرص بلا مرجع في الكود.**
      //
      // `guardian_distance_10m` · `_8m` · `_5m` كانت معزولة تماماً، بينما
      // `guardian_engagement_3m` أعلاه **يعمل**. أي أن الميزة بُنيت حتى ٣ أمتار
      // وتوقّفت قبل سلّمها: اللاعب الكفيف يسمع خطوة الحارس «قريبة أو بعيدة»
      // (`guardianStepProfile`، حدّه ١٠ أمتار) ثم يقفز الحكم إلى الاشتباك —
      // **بلا تحذير بينهما**. وهذا الربط هو نصف الإصلاح، ونصفه الآخر في
      // `match.js` (كشف عبور النطاق) و`_eventText` أدناه (النطق).
      'guardian_proximity' => _proximityAsset(data),
      'runner_rescued' => 'rescue_success.wav',
      'airdrop_spawned' => 'airdrop_incoming.wav',
      'airdrop_claimed' => 'airdrop_opened.wav',
      'airdrop_expired' => 'airdrop_empty.wav',
      'invisibility_activated' => 'invisibility_start.wav',
      'invisibility_expired' => 'invisibility_end.wav',
      'speed_activated' => 'speed_start.wav',
      'speed_expired' => 'speed_end.wav',
      'phase_started' => 'stage_start_stinger.wav',
      'finalist_qualified' => 'finalist_qualified.wav',
      'final_start' => 'final_start.wav',
      'match_won' => _matchWonAsset(data),
      'encounter_claimed' => 'encounter_claim.wav',
      'encounter_released' => 'encounter_release.wav',
      // هذا التنبيه يخصّ المهاجم (الهارب) وحده؛ المتفرج والحارس لا يملكان فعل الهجوم هنا.
      'attack_available' =>
        canRunnerAttack ? 'island_card_whoosh.wav' : null,
      'guardian_query_result' ||
      'runners_query_result' => 'island_proximity_scanner.wav',
      'effect_time_result' => 'island_ui_click.wav',
      'region_changed' =>
        eventUserId == currentUserId ? 'region_transition.wav' : null,
      _ => null,
    };
    if (event.name == 'engagement_started') {
      unawaited(_playCombat('island_guardian_growl.wav', volume: 0.72));
    } else if (event.name == 'encounter_claimed') {
      unawaited(
        _play(
          'island_guardian_step_heavy.wav',
          volume: 0.42,
          layer: ImportedGameAudioLayer.alert,
        ),
      );
    } else if (event.name == 'phase_started') {
      final phase = (data['phase'] as num?)?.toInt();
      if (phase == 2) {
        unawaited(
          _play(
            'island_bats_night_loop.mp3',
            volume: 0.32,
            layer: ImportedGameAudioLayer.alert,
          ),
        );
        unawaited(
          Future<void>.delayed(const Duration(seconds: 4)).then(
            (_) => _service.stopImportedGameEffect(
              '${_assetPrefix}island_bats_night_loop.mp3',
            ),
          ),
        );
      } else if (phase == 3) {
        unawaited(
          _play(
            'island_dark_drone.wav',
            volume: 0.36,
            layer: ImportedGameAudioLayer.alert,
          ),
        );
        unawaited(
          Future<void>.delayed(const Duration(seconds: 4)).then(
            (_) => _service.stopImportedGameEffect(
              '${_assetPrefix}island_dark_drone.wav',
            ),
          ),
        );
      } else if ((phase ?? 0) >= 4) {
        unawaited(
          _play(
            'island_guardian_roar.wav',
            volume: 0.65,
            layer: ImportedGameAudioLayer.alert,
          ),
        );
      }
    } else if (event.name == 'runner_jumped' &&
        eventUserId == currentUserId &&
        data['region'] == 'south') {
      unawaited(
        _play(
          'island_water_texture_detail.wav',
          volume: 0.55,
          layer: ImportedGameAudioLayer.alert,
        ),
      );
    } else if (event.name == 'region_changed' &&
        eventUserId == currentUserId &&
        data['region'] == 'south') {
      unawaited(
        _play(
          'island_water_texture_ambient.wav',
          volume: 0.52,
          layer: ImportedGameAudioLayer.alert,
        ),
      );
    }
    if (asset == null) return Future<void>.value();
    return _play(asset, layer: _layerForEvent(event.name));
  }

  /// **يصنّف كل حدث في إحدى الطبقات الثلاث (ع١٤).**
  ///
  /// والتصنيف **دلالي لا اعتباطي**: القاعدة أن صوتاً لا يجوز أن يقطع صوتاً
  /// آخر إن كانا يحملان معلومتين عن **الحدث نفسه**. فالضربة والإصابة حدثٌ
  /// واحد ⇒ طبقة `combat`. والنقر والاستعلام لا يحملان معلومة حدث ⇒ `ui`،
  /// فلا يقطعان قتالاً جارياً. وما بينهما (تأثيرات، انتقالات، إمداد) `alert`.
  ///
  /// **والحرجة هنا `ui`:** لو وُضعت على `alert` لقطع نقرُ اللاعب أثناء القتال
  /// صوتَ الإصابة — وهو ما شكا منه اللاعب («أصوات كثيرة لا تُشغَّل»). فالفصل
  /// يجعل النقر يقع **فوق** الصوت لا **بدلاً منه**.
  ImportedGameAudioLayer _layerForEvent(String eventName) {
    return switch (eventName) {
      // قتال: معلومة عن ضربة يجري الآن.
      'runner_attack_launched' ||
      'guardian_attack_launched' ||
      'runner_struck_by_guardian' ||
      'runner_struck' ||
      'runner_defeated' ||
      'guardian_defeated' ||
      'engagement_started' ||
      'match_won' => ImportedGameAudioLayer.combat,
      // واجهة: فعل طلبه اللاعب، لا معلومة عن حدث في المباراة.
      'guardian_query_result' ||
      'runners_query_result' ||
      'effect_time_result' => ImportedGameAudioLayer.ui,
      // تنبيه: تغيّر حال أو انتقال مرحلة.
      _ => ImportedGameAudioLayer.alert,
    };
  }

  Future<void> duckForAnnouncement() => _service.duckImportedGameAudio();

  /// **مقطع سلّم الاقتراب: واحد لكل نطاق، وواحد للابتعاد.**
  ///
  /// **والمقاطع الأربعة مقيسة لا مفترضة** (تحليل الغلاف والعبور الصفري لكل
  /// ملف)، والمهمّ أنها **ليست نطقاً** — فلا تعارض بينها وبين إعلان قارئ
  /// الشاشة الذي يحمل الرقم:
  ///
  /// - `10m` (١٫٠٠ ث): **فرش ضجيج مستمرّ** — غلاف ثابت بلا فواصل ولا نغمة.
  /// - `8m` (١٫٠٠ ث): **طرقة واحدة** بذيل متلاشٍّ (الغلاف يهبط ٢٨ ضعفاً).
  /// - `5m` (١٫٠٠ ث): **نبض دوري** — النمط نفسه يتكرّر **أربع مرات** في الثانية
  ///   بقيم متطابقة، أي أنه إيقاع لا كلمة.
  /// - `far_cue` (٣٫٢٠ ث): نغمة متطوّرة ثم عصف ضجيجي — إشارة «انفرج الأمر».
  ///
  /// فهي **سلّم إلحاح بالطابع لا بالأرقام**: فرش ← طرقة ← نبض ← اشتباك. ولهذا
  /// يُشغَّل المقطع **و**يُعلن الرقم معاً بلا تكرار للمعنى.
  ///
  /// **والابتعاد له مقطع واحد لا ثلاثة** عن قصد: اللاعب يحتاج أن يعرف أن الضغط
  /// انفرج، لا أن يُخبر بكل نطاق يتراجع عنه الحارس.
  String? _proximityAsset(Map<String, dynamic> data) {
    if (data['kind'] == 'retreat') return 'guardian_far_cue.wav';
    return switch ((data['band'] as num?)?.toInt()) {
      10 => 'guardian_distance_10m.wav',
      8 => 'guardian_distance_8m.wav',
      5 => 'guardian_distance_5m.wav',
      _ => null,
    };
  }

  String? _movementAsset(Map<String, dynamic> data) {
    final actorRole = data['role'] as String?;
    if (actorRole == 'runner') {
      final surface =
          data['surface'] as String? ??
          _surfaceForRegion(data['region'] as String?);
      return 'runner_step_${surface}_one.wav';
    }
    if (actorRole == 'guardian') {
      return switch (data['stepProfile'] as String?) {
        'run' => 'guardian_run_one.wav',
        'near' => 'guardian_step_near_one.wav',
        _ => 'guardian_step_far_one.wav',
      };
    }
    return null;
  }

  String _surfaceForRegion(String? region) {
    switch (region) {
      case 'south':
        return 'wet';
      case 'west':
        return 'stone';
      case 'east':
      case 'north':
        return 'grass';
      case 'center':
      default:
        return 'stone';
    }
  }

  /// **صوت الفوز يُسمعه الجميع** (قرار المالك) — والشرط الذي كان هنا هو ما
  /// منع ذلك، وكان مقلوباً في الاتجاهين:
  ///
  /// ```dart
  /// if (winnerId != currentUserId && currentRole != winnerRole) return null;
  /// ```
  ///
  /// أي أنه يُسمع لمن **هو** الفائز (بالمعرّف) أو لمن **دوره** دور الفائز —
  /// ولا يُسمع لخصمه ولا للمتفرّج، وهو أسوأ ما يمكن في تطبيق موجَّه لقارئ
  /// الشاشة: من خسر لا يسمع أن المباراة انتهت، فيبقى ينتظر حركة لن تأتي.
  /// ولم يكن الحلّ قلب الشرط (فالقلب يُسمع الخاسر وحده)، بل **حذفه**: الصوت
  /// يُعزف لكل من وصلته اللقطة، ونوعه يتبع دور الفائز.
  String _matchWonAsset(Map<String, dynamic> data) {
    final winnerRole = data['winnerRole'] as String?;
    return winnerRole == 'guardian' ? 'win_guardian.wav' : 'win_runner.wav';
  }

  String _strikeAsset(Map<String, dynamic> data) {
    final strike = (data['strike'] as num?)?.toInt() ?? 1;
    if (strike <= 1) return 'guardian_strike_1.wav';
    return 'guardian_strike_2.wav';
  }

  /// يشغّل مؤثراً في **نطاق معزول** (ع١٥): **لكل ملف صوت مشغّل خاص به**،
  /// فلا يقطع صوتٌ صوتاً ولو نزلت عدّة مؤثرات في اللحظة نفسها.
  ///
  /// و`layer` هنا **بوّابة دلالية لا تقسيم مشغّلات** (وهو ما كان في ع١٤
  /// فسقط): تمريره غير الفارغ يعني «أفرد لهذا الملف مشغّلاً خاصاً»، وتركه
  /// يعني السلوك القديم (مشغل مشترك واحد) — وهو ما تعتمد عليه الألعاب
  /// المستوردة الأخرى فلا يتغيّر سلوكها بحرف.
  ///
  /// والتمرير صريح في كل نداء من `onEvent` ولا يُترك ضمنياً، لأن النسيان
  /// يعني عودة القطع بصمت.
  Future<void> _play(
    String fileName, {
    double volume = 1.0,
    double speed = 1.0,
    required ImportedGameAudioLayer layer,
  }) => _service.playImportedGameEffect(
    '$_assetPrefix$fileName',
    relativeVolume: volume,
    speed: speed,
    layer: layer,
  );

  /// اختصار لطبقة القتال — لأنها الموضع الذي كان العطل فيه أظهر ما يكون
  /// (`guardian_damaged` يطلب صوتين معاً)، فأُفرد له اسم واضح.
  Future<void> _playCombat(String fileName, {double volume = 1.0}) =>
      _play(fileName, volume: volume, layer: ImportedGameAudioLayer.combat);

  /// يشغّل مقاطع التعليق الصوتي (ElevenLabs) متتابعة بلغة اللاعب عند إيقاف قارئ الشاشة.
  Future<bool> speakVoiceCues(
    List<String> cues, {
    required String languageCode,
    bool interrupt = false,
  }) => _service.playImportedGameVoiceSequence(
    DarkIslandVoicePack.assetPathsFor(languageCode, cues),
    interrupt: interrupt,
  );
}

