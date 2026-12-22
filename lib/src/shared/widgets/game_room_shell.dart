import 'package:material_ui/material_ui.dart';

import 'gameplanet_scaffold.dart';

/// قالب مستقل لغرف الألعاب المستقبلية. تحتفظ كل لعبة بملف شاشة ووحدة منطق
/// خاصين بها، وتحقن فقط النتيجة وأزرارها أو بطاقاتها في هذا القالب.
class GameRoomShell extends StatelessWidget {
  const GameRoomShell({
    super.key,
    required this.gameTitle,
    required this.results,
    required this.gameControls,
    this.roomActions = const [],
  });

  final String gameTitle;
  final Widget results;
  final List<Widget> gameControls;
  final List<Widget> roomActions;

  @override
  Widget build(BuildContext context) {
    return GamePlanetScaffold(
      title: gameTitle,
      showBackButton: true,
      actions: roomActions,
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [results, const SizedBox(height: 20), ...gameControls],
      ),
    );
  }
}
