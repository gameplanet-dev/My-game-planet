export class MaintenanceControlObject {
  constructor(state) {
    this.state = state;
  }

  async fetch(request) {
    if (request.method === 'GET' && request.url.endsWith('/assets')) {
      return json((await this.state.storage.get('assetsManifest')) || defaultAssetsManifest());
    }
    if (request.method === 'PUT' && request.url.endsWith('/assets')) {
      let manifest;
      try {
        manifest = await request.json();
      } catch (_) {
        return json({ error: 'invalid_request' }, 400);
      }
      await this.state.storage.put('assetsManifest', manifest);
      return json(manifest);
    }
    if (request.method === 'DELETE' && request.url.endsWith('/alert')) {
      await this.state.storage.delete('broadcastAlert');
      const currentConfig = (await this.state.storage.get('config')) || {};
      delete currentConfig.broadcastAlert;
      currentConfig.maintenanceMessage = '';
      await this.state.storage.put('config', currentConfig);
      return json({ status: 'alert_deleted' });
    }
    if (request.method === 'GET') {
      return json((await this.state.storage.get('config')) || {});
    }
    if (request.method !== 'PUT') return json({ error: 'method_not_allowed' }, 405);
    let config;
    try {
      config = await request.json();
    } catch (_) {
      return json({ error: 'invalid_request' }, 400);
    }
    if (!config.maintenanceMessage || !config.maintenanceMessage.trim()) {
      delete config.broadcastAlert;
      await this.state.storage.delete('broadcastAlert');
    }
    await this.state.storage.put('config', config);
    return json(config);
  }
}

function defaultAssetsManifest() {
  return { version: 'assets-1', files: [] };
}

function json(body, status = 200) {
  return new Response(JSON.stringify(body), {
    status,
    headers: { 'Content-Type': 'application/json; charset=utf-8' },
  });
}
