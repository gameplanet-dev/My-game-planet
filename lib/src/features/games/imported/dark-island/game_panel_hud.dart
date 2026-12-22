part of 'game_panel.dart';

class _DarkIslandAtmosphericHud extends StatefulWidget {
  const _DarkIslandAtmosphericHud({
    required this.snapshot,
    required this.mode,
    required this.strings,
  });

  final DarkIslandSnapshot snapshot;
  final String mode;
  final AppStrings strings;

  @override
  State<_DarkIslandAtmosphericHud> createState() => _DarkIslandAtmosphericHudState();
}

class _DarkIslandAtmosphericHudState extends State<_DarkIslandAtmosphericHud>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  String _hudRegionName(String? region) {
    switch (region) {
      case 'north':
        return widget.strings.text('الشمالية');
      case 'south':
        return widget.strings.text('الجنوبية');
      case 'east':
        return widget.strings.text('الشرقية');
      case 'west':
        return widget.strings.text('الغربية');
      case 'center':
        return widget.strings.text('الوسطى');
      default:
        return widget.strings.text('غير معروفة');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final gp = context.gp;
    final snapshot = widget.snapshot;
    final isAttack = widget.mode == 'attack';
    final phase = snapshot.phase.clamp(1, 5);
    final highContrast = gp.isHighContrast;
    final modeAccent = isAttack ? gp.warning : gp.online;
    final guardianHealthAccent = highContrast
        ? gp.warning
        : (isDark ? const Color(0xFFFF8A92) : const Color(0xFFB71C1C));
    final onOnlineColor =
        ThemeData.estimateBrightnessForColor(gp.online) == Brightness.dark
            ? Colors.white
            : Colors.black;
    final currentModeLabel = isAttack
        ? widget.strings.text('الهجوم')
        : widget.strings.text('الدفاع');
    final cooldownSeconds = snapshot.attackCooldownMs > 0
        ? (snapshot.attackCooldownMs / 1000).ceil()
        : 0;
    final directionLabel = snapshot.direction == 'backward'
        ? widget.strings.text('الخلف')
        : widget.strings.text('الأمام');

    final summaryParts = <String>[
      widget.strings.text('المرحلة {phase} — الوضع: {mode}', {
        'phase': phase,
        'mode': currentModeLabel,
      }),
      if (snapshot.region != null && snapshot.distance != null)
        widget.strings.text(
          'الموقع: المنطقة {region}، {distance} متر، الاتجاه: {direction}',
          {
            'region': _hudRegionName(snapshot.region),
            'distance': snapshot.distance!,
            'direction': directionLabel,
          },
        ),
      widget.strings.text('الحارسة: {strikes} ضربات متبقية', {
        'strikes': snapshot.guardianHealth,
      }),
      if (snapshot.runnerHealth != null)
        widget.strings.text('ضرباتك المتبقية: {strikes}', {
          'strikes': snapshot.runnerHealth!,
        }),
      if (cooldownSeconds > 0)
        widget.strings.text('تهدئة الهجوم: {seconds} ثانية', {
          'seconds': cooldownSeconds,
        }),
    ];

    return Semantics(
      container: true,
      label: summaryParts.join('. '),
      child: ExcludeSemantics(
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 10),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: highContrast
                  ? (isDark
                      ? const [Color(0xFF000000), Color(0xFF0A0A0A)]
                      : const [Color(0xFFFFFFFF), Color(0xFFF5F5F5)])
                  : (isDark
                      ? const [Color(0xFF0F1B2B), Color(0xFF070D18)]
                      : const [Color(0xFFFFFFFF), Color(0xFFE9F0FA)]),
            ),
            border: Border.all(
              color: highContrast
                  ? gp.hairlineStrong
                  : modeAccent.withValues(alpha: 0.45),
              width: highContrast ? 2.0 : 1.2,
            ),
            boxShadow: (isDark && !highContrast)
                ? [
                    BoxShadow(
                      color: modeAccent.withValues(alpha: 0.08),
                      blurRadius: 18,
                      spreadRadius: 1,
                    ),
                  ]
                : const [],
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(5, (index) {
                  final p = index + 1;
                  final isCurrent = p == phase;
                  final isCompleted = p < phase;

                  return Expanded(
                    child: Row(
                      children: [
                        AnimatedBuilder(
                          animation: _pulseController,
                          builder: (context, _) {
                            final pulse = _pulseController.value;
                            return Container(
                              width: 26,
                              height: 26,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: isCurrent
                                    ? gp.online
                                    : (isCompleted
                                        ? gp.online.withValues(alpha: highContrast ? 0.85 : 0.35)
                                        : (isDark
                                            ? const Color(0xFF192538)
                                            : const Color(0xFFD3DEEE))),
                                border: highContrast
                                    ? Border.all(color: gp.hairlineStrong, width: 1.5)
                                    : null,
                                boxShadow: (isCurrent && !highContrast)
                                    ? [
                                        BoxShadow(
                                          color: gp.online.withValues(alpha: 0.4 + pulse * 0.4),
                                          blurRadius: 8 + pulse * 6,
                                          spreadRadius: 1,
                                        ),
                                      ]
                                    : const [],
                              ),
                              child: Center(
                                child: isCompleted
                                    ? Icon(Icons.check, size: 14, color: onOnlineColor)
                                    : Text(
                                        '$p',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                          color: isCurrent
                                              ? onOnlineColor
                                              : (highContrast
                                                  ? theme.colorScheme.onSurface
                                                  : gp.mutedText),
                                        ),
                                      ),
                              ),
                            );
                          },
                        ),
                        if (index < 4)
                          Expanded(
                            child: Container(
                              height: 2,
                              color: isCompleted
                                  ? gp.online.withValues(alpha: highContrast ? 0.9 : 0.5)
                                  : (isDark
                                      ? const Color(0xFF1E2D42)
                                      : const Color(0xFFD3DEEE)),
                            ),
                          ),
                      ],
                    ),
                  );
                }),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                      decoration: BoxDecoration(
                        color: modeAccent.withValues(alpha: highContrast ? 0.18 : 0.12),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: modeAccent.withValues(alpha: highContrast ? 1.0 : 0.5),
                          width: highContrast ? 1.5 : 1,
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            isAttack ? Icons.flash_on_rounded : Icons.shield_rounded,
                            size: 18,
                            color: modeAccent,
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              currentModeLabel,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: modeAccent,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF141F32) : const Color(0xFFE8EEF6),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: highContrast
                              ? gp.hairlineStrong
                              : theme.colorScheme.outlineVariant.withValues(alpha: 0.5),
                          width: highContrast ? 1.5 : 1,
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.security_rounded,
                            size: 16,
                            color: guardianHealthAccent,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            '${snapshot.guardianHealth}',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w900,
                              color: guardianHealthAccent,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              widget.strings.text('ضربات'),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11,
                                color: gp.mutedText,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (snapshot.runnerHealth != null) ...[
                    const SizedBox(width: 10),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                        decoration: BoxDecoration(
                          color: isDark ? const Color(0xFF141F32) : const Color(0xFFE8EEF6),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: highContrast
                                ? gp.hairlineStrong
                                : gp.online.withValues(alpha: 0.45),
                            width: highContrast ? 1.5 : 1,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.favorite_rounded,
                              size: 16,
                              color: gp.online,
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                '${snapshot.runnerHealth}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w900,
                                  color: gp.online,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              if (snapshot.distance != null) ...[
                const SizedBox(height: 12),
                _buildSpatialTrack(
                  context,
                  distance: snapshot.distance!.clamp(0, 50),
                  direction: snapshot.direction ?? 'forward',
                  regionLabel: _hudRegionName(snapshot.region),
                  directionLabel: directionLabel,
                  airdropDistance: snapshot.airdrop?.active == true &&
                          snapshot.airdrop?.region == snapshot.region
                      ? snapshot.airdrop!.distance.clamp(0, 50)
                      : null,
                  accent: modeAccent,
                  isDark: isDark,
                  highContrast: highContrast,
                  gp: gp,
                ),
              ],
              if (cooldownSeconds > 0) ...[
                const SizedBox(height: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      widget.strings.text('تهدئة الهجوم: {seconds} ثانية', {
                        'seconds': cooldownSeconds,
                      }),
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: gp.warning,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: (snapshot.attackCooldownMs / 2000).clamp(0.0, 1.0),
                        minHeight: 5,
                        backgroundColor:
                            isDark ? const Color(0xFF192538) : const Color(0xFFD3DEEE),
                        valueColor: AlwaysStoppedAnimation<Color>(gp.warning),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSpatialTrack(
    BuildContext context, {
    required int distance,
    required String direction,
    required String regionLabel,
    required String directionLabel,
    required int? airdropDistance,
    required Color accent,
    required bool isDark,
    required bool highContrast,
    required GamePlanetSemantics gp,
  }) {
    final ratio = (distance / 50.0).clamp(0.0, 1.0);
    final airdropRatio =
        airdropDistance != null ? (airdropDistance / 50.0).clamp(0.0, 1.0) : null;
    final backward = direction == 'backward';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF101929) : const Color(0xFFF3F6FC),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: highContrast
              ? gp.hairlineStrong
              : accent.withValues(alpha: 0.25),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(
                backward ? Icons.arrow_back_rounded : Icons.arrow_forward_rounded,
                size: 16,
                color: accent,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  '$regionLabel • ${distance}m • $directionLabel',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Directionality(
            textDirection: TextDirection.ltr,
            child: SizedBox(
              height: 16,
              child: Stack(
                alignment: Alignment.centerLeft,
                children: [
                  Container(
                    height: 4,
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF1E2D42) : const Color(0xFFD3DEEE),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  if (airdropRatio != null)
                    Align(
                      alignment: Alignment(-1.0 + 2.0 * airdropRatio, 0),
                      child: Icon(
                        Icons.inventory_2_rounded,
                        size: 14,
                        color: gp.warning,
                      ),
                    ),
                  Align(
                    alignment: Alignment(-1.0 + 2.0 * ratio, 0),
                    child: Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: accent,
                        border: Border.all(
                          color: isDark ? Colors.black : Colors.white,
                          width: 2,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
