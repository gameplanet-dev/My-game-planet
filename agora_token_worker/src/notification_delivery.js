import { deliverFcmNotification } from './fcm_notifications.js';

/// كائن واحد لكل حدث يمنع إرسال إشعارين عند إعادة محاولة التطبيق بعد نجاح الكتابة.
export class NotificationDeliveryObject {
  constructor(state, env) {
    this.state = state;
    this.env = env;
  }

  async fetch(request) {
    const delivered = await this.state.storage.get('delivered');
    if (delivered) return json({ status: 'already_delivered' });
    let event;
    try {
      event = await request.json();
    } catch (_) {
      return json({ error: 'invalid_request' }, 400);
    }
    const result = await deliverFcmNotification(this.env, event);
    if (!result.ok) return json({ error: result.reason }, 502);
    await this.state.storage.put('delivered', true);
    await this.state.storage.setAlarm(Date.now() + 7 * 24 * 60 * 60 * 1000);
    return json({ status: result.reason });
  }

  async alarm() {
    await this.state.storage.deleteAll();
  }
}

function json(body, status = 200) {
  return new Response(JSON.stringify(body), {
    status,
    headers: { 'Content-Type': 'application/json; charset=utf-8' },
  });
}
