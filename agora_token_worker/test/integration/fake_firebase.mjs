/**
 * خادم وهمي لـ Firebase / Firestore يعمل على localhost في أثناء اختبار
 * التكامل. نضع العنوان الحقيقي في متغيرات البيئة، فلا نحتاج تعديل كود
 * الإنتاج: workerd يستدعي خدمة Firestore عبر fetch تماماً كالمعتاد.
 */
import http from 'node:http';

const ROOMS = new Map();
const TOKENS = new Map();
const USERS = new Map();
const TICKETS = new Map();

export function registerRoom(roomId, ownerId, memberIds) {
  ROOMS.set(roomId, {
    ownerId,
    members: memberIds.map((uid) => ({
      uid,
      userId: uid,
      role: uid === ownerId ? 'owner' : 'member',
      displayName: uid === ownerId ? 'المالك' : `لاعب ${uid}`,
    })),
  });
}

export function registerToken(token, uid, email, emailVerified = true) {
  TOKENS.set(token, { uid, email: email ?? `${uid}@example.test`, emailVerified });
}

/// وثيقة `users/{uid}` — يقرأها `verifyFirebaseUser` لمعرفة `role`.
export function registerUser(uid, fields) {
  USERS.set(uid, fields);
}

/// وثيقة `supportTickets/{id}` — يقرأها مسار إشعار ردّ الإدارة.
export function registerTicket(ticketId, fields) {
  TICKETS.set(ticketId, fields);
}

function sendJson(res, status, body) {
  const payload = JSON.stringify(body);
  res.writeHead(status, { 'Content-Type': 'application/json' });
  res.end(payload);
}

function parseDocumentPath(pathname) {
  // /v1/projects/{p}/databases/(default)/documents/rooms/{roomId}[/members/{uid}]
  const marker = '/documents/';
  const index = pathname.indexOf(marker);
  if (index === -1) return null;
  const rest = pathname.slice(index + marker.length);
  const parts = rest.split('/').filter(Boolean);
  return parts;
}

export async function startFakeFirebase() {
  const server = http.createServer(async (req, res) => {
    const url = new URL(req.url, `http://${req.headers.host}`);
    const pathname = url.pathname;
    if (process.env.FAKE_FIREBASE_DEBUG) {
      console.log('[fake-firebase]', req.method, pathname);
    }

    // تسجيل الدخول: يُستخدم للتحقق من رمز المستخدم.
    if (pathname === '/v1/accounts:lookup') {
      let body = '';
      for await (const chunk of req) body += chunk;
      let idToken = '';
      try {
        idToken = JSON.parse(body).idToken || '';
      } catch (_) {}
      const user = TOKENS.get(idToken);
      if (!user) return sendJson(res, 400, { error: { message: 'INVALID_ID_TOKEN' } });
      return sendJson(res, 200, {
        users: [{ localId: user.uid, email: user.email, emailVerified: user.emailVerified !== false }],
      });
    }

    // إنشاء/تحديث رمز حساب خدمة.
    if (pathname.endsWith('/token') || pathname === '/token') {
      return sendJson(res, 200, {
        access_token: 'fake-access-token',
        expires_in: 3600,
        token_type: 'Bearer',
      });
    }

    // التحقق من رمز الدخول: identitytoolkit.
    if (pathname === '/v1/accounts:lookup') {
      let body = '';
      for await (const chunk of req) body += chunk;
      let idToken = '';
      try {
        idToken = JSON.parse(body || '{}').idToken || '';
      } catch (_) {}
      const account = TOKENS.get(idToken);
      if (!account) {
        return sendJson(res, 400, {
          error: { code: 400, message: 'INVALID_ID_TOKEN' },
        });
      }
      return sendJson(res, 200, {
        users: [{ localId: account.uid, email: account.email, emailVerified: account.emailVerified !== false }],
      });
    }

    // قراءة وثيقة Firestore.
    if (req.method === 'GET') {
      const parts = parseDocumentPath(pathname);
      if (!parts) return sendJson(res, 404, { error: { message: 'not found' } });
      const [collection, roomId, sub, memberId] = parts;
      if (collection === 'users' && roomId && !sub) {
        const user = USERS.get(roomId);
        if (!user) return sendJson(res, 404, { error: { message: 'not found' } });
        return sendJson(res, 200, {
          name: `projects/p/databases/(default)/documents/users/${roomId}`,
          fields: user,
        });
      }
      if (collection === 'supportTickets' && roomId && !sub) {
        const ticket = TICKETS.get(roomId);
        if (!ticket) return sendJson(res, 404, { error: { message: 'not found' } });
        return sendJson(res, 200, {
          name: `projects/p/databases/(default)/documents/supportTickets/${roomId}`,
          fields: ticket,
        });
      }
      if (collection !== 'rooms') {
        return sendJson(res, 404, { error: { message: 'not found' } });
      }
      const room = ROOMS.get(roomId);
      if (!room) {
        if (process.env.FAKE_FIREBASE_DEBUG) {
          console.log('[fake-firebase] room not registered:', roomId, '| known:', [...ROOMS.keys()]);
        }
        return sendJson(res, 404, { error: { message: 'not found' } });
      }

      if (sub === 'members' && memberId) {
        const member = room.members.find((m) => m.uid === memberId);
        if (!member) return sendJson(res, 404, { error: { message: 'not found' } });
        return sendJson(res, 200, {
          name: `projects/p/databases/(default)/documents/rooms/${roomId}/members/${memberId}`,
          fields: {
            uid: { stringValue: member.uid },
            role: { stringValue: member.role },
            displayName: { stringValue: member.displayName },
          },
        });
      }

      // قائمة الأعضاء: /rooms/{roomId}/members
      if (sub === 'members' && !memberId) {
        return sendJson(res, 200, {
          documents: room.members.map((member) => ({
            name: `projects/p/databases/(default)/documents/rooms/${roomId}/members/${member.uid}`,
            fields: {
              uid: { stringValue: member.uid },
              userId: { stringValue: member.uid },
              role: { stringValue: member.role },
              displayName: { stringValue: member.displayName },
            },
          })),
        });
      }

      // وثيقة الغرفة نفسها: ownerId.
      return sendJson(res, 200, {
        name: `projects/p/databases/(default)/documents/rooms/${roomId}`,
        fields: { ownerId: { stringValue: room.ownerId } },
      });
    }

    // قائمة الأعضاء (runQuery) وكتابة Firestore: نعيد نجاحاً فارغاً.
    if (pathname.includes(':runQuery')) {
      return sendJson(res, 200, []);
    }
    if (pathname.includes(':commit')) {
      return sendJson(res, 200, {});
    }
    return sendJson(res, 200, {});
  });

  await new Promise((resolve) => server.listen(0, '127.0.0.1', resolve));
  const { port } = server.address();
  return {
    origin: `http://127.0.0.1:${port}`,
    close: () => new Promise((resolve) => server.close(resolve)),
  };
}
