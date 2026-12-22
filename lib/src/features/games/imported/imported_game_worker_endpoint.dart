// Design reminder: imported games use this common endpoint helper instead of
// embedding a Worker domain in each game client. The route itself is checked
// by the importer and registered server-side before a game can be built.
class ImportedGameWorkerEndpoint {
  const ImportedGameWorkerEndpoint._();

  static const _baseEndpoint = String.fromEnvironment(
    'GAME_WORKER_BASE',
    defaultValue: 'wss://gameplanet-agora-token.oussamma6767.workers.dev',
  );

  static Uri webSocketUri({
    required String routePrefix,
    required String roomId,
  }) {
    final base = Uri.parse(_baseEndpoint);
    final normalizedRoute = routePrefix.startsWith('/')
        ? routePrefix.substring(1)
        : routePrefix;
    final basePath = base.path.endsWith('/')
        ? base.path.substring(0, base.path.length - 1)
        : base.path;
    // Avoid double slash when base.path is '/' or empty.
    final combined = basePath.isEmpty
        ? '/$normalizedRoute/$roomId'
        : '$basePath/$normalizedRoute/$roomId';
    return base.replace(path: combined.replaceAll('//', '/'));
  }

  static Uri httpUri({required String routePrefix, required String roomId}) {
    final socketUri = webSocketUri(routePrefix: routePrefix, roomId: roomId);
    return socketUri.replace(
      scheme: socketUri.scheme == 'wss' ? 'https' : 'http',
    );
  }
}
