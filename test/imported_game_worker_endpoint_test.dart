import 'package:flutter_test/flutter_test.dart';
import 'package:gameplanet/src/features/games/imported/imported_game_worker_endpoint.dart';

void main() {
  test('builds a game websocket URL from the shared Worker base', () {
    final uri = ImportedGameWorkerEndpoint.webSocketUri(
      routePrefix: '/v1/audio-dice',
      roomId: 'room_123',
    );

    expect(
      uri.toString(),
      'wss://gameplanet-agora-token.oussamma6767.workers.dev/v1/audio-dice/room_123',
    );
  });

  test('uses HTTPS when an imported game needs an HTTP request', () {
    final uri = ImportedGameWorkerEndpoint.httpUri(
      routePrefix: '/v1/audio-dice',
      roomId: 'room_123',
    );

    expect(uri.scheme, 'https');
    expect(uri.path, '/v1/audio-dice/room_123');
  });
}
