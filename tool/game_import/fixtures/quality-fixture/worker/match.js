export class QualityFixtureMatchObject {
  static protocolServerMessages = ['snapshot', 'event', 'player_replaced', 'error'];

  constructor(state, env) {
    this.state = state;
    this.env = env;
  }

  async fetch(request) {
    if (request.headers.get('Upgrade')?.toLowerCase() !== 'websocket') {
      return new Response(JSON.stringify({ type: 'error', code: 'upgrade_required' }), {
        status: 426,
        headers: { 'Content-Type': 'application/json' },
      });
    }
    const pair = new WebSocketPair();
    const [client, server] = Object.values(pair);
    server.accept();
    server.send(JSON.stringify({ type: 'snapshot', state: 'ready' }));
    server.addEventListener('message', (event) => {
      let message;
      try {
        message = JSON.parse(event.data);
      } catch (_) {
        server.send(JSON.stringify({ type: 'error', code: 'invalid_json' }));
        return;
      }
      if (message.type === 'join') {
        server.send(JSON.stringify({ type: 'event', name: 'member_joined' }));
      } else if (message.type === 'move') {
        server.send(JSON.stringify({ type: 'event', name: 'move_accepted' }));
      } else if (message.type === 'replace_player') {
        server.send(JSON.stringify({ type: 'player_replaced', outgoingPlayerId: message.payload?.outgoingPlayerId ?? '', incomingPlayerId: message.payload?.incomingPlayerId ?? '' }));
      } else {
        server.send(JSON.stringify({ type: 'error', code: 'unknown_message' }));
      }
    });
    return new Response(null, { status: 101, webSocket: client });
  }
}
