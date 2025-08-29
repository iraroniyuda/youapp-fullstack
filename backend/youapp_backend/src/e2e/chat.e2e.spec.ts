import { INestApplication, ValidationPipe } from '@nestjs/common';
import { MongooseModule } from '@nestjs/mongoose';
import { Test } from '@nestjs/testing';
import { MongoMemoryServer } from 'mongodb-memory-server';
import * as request from 'supertest';

// =======================
// Types & small helpers
// =======================
type AgentLike = ReturnType<typeof request.agent>;

const bearer = (t: string) => (/^Bearer\s+/i.test(t) ? t : `Bearer ${t}`);
const stripBearer = (s?: string) => (s ? s.replace(/^Bearer\s+/i, '').trim() : undefined);
const looksLikeJwt = (s?: string) => !!s && s.split('.').length === 3;

type AuthBundle = {
  raw: string;      // JWT mentah
  bearer: string;   // "Bearer <jwt>"
  cookies: string[];// Set-Cookie dari login (jika ada)
};

// Ambil JWT dari header/body/Set-Cookie (robust)
function extractAuth(res: request.Response): AuthBundle {
  const authH: string | undefined = (res.headers as any)['authorization'] || (res.headers as any)['Authorization'];
  const fromHeader = stripBearer(authH);
  if (looksLikeJwt(fromHeader)) {
    return { raw: fromHeader!, bearer: `Bearer ${fromHeader}`, cookies: (res.headers['set-cookie'] as any) ?? [] };
  }

  const b = res.body ?? {};
  const candidates: (string | undefined)[] = [
    b.access_token, b.accessToken, b.token, b.jwt,
    b?.data?.access_token, b?.data?.accessToken, b?.data?.token, b?.data?.jwt,
  ];
  for (const c of candidates) {
    const raw = stripBearer(c);
    if (looksLikeJwt(raw)) {
      return { raw: raw!, bearer: `Bearer ${raw}`, cookies: (res.headers['set-cookie'] as any) ?? [] };
    }
  }

  const cookies: string[] = (res.headers['set-cookie'] as any) ?? [];
  for (const ck of cookies) {
    const m = ck.match(/=\s*([^;]+)/);
    if (m && looksLikeJwt(m[1])) {
      return { raw: m[1], bearer: `Bearer ${m[1]}`, cookies };
    }
  }

  if (typeof b === 'string') {
    const raw = stripBearer(b);
    if (looksLikeJwt(raw)) {
      return { raw: raw!, bearer: `Bearer ${raw}`, cookies: (res.headers['set-cookie'] as any) ?? [] };
    }
  }

  throw new Error('No JWT token found in login response');
}

// base64url decode (tanpa verifikasi, untuk ambil payload)
function base64urlToUtf8(s: string): string {
  const padLen = (4 - (s.length % 4)) % 4;
  const base64 = s.replace(/-/g, '+').replace(/_/g, '/') + '='.repeat(padLen);
  return Buffer.from(base64, 'base64').toString('utf8');
}

function getUserIdFromToken(rawToken: string): string {
  const token = stripBearer(rawToken) ?? rawToken;
  const parts = token.split('.');
  if (parts.length !== 3) throw new Error('Invalid JWT format');
  const payloadJson = base64urlToUtf8(parts[1]);
  const payload = JSON.parse(payloadJson);
  const id = payload.userId ?? payload.sub ?? payload._id ?? payload.id;
  if (!id) throw new Error('No userId/sub in JWT payload');
  return String(id);
}

/**
 * Pasang header auth tanpa menyentuh Cookie (biarkan agent kirim cookie login otomatis).
 */
function withAuth(req: request.Test, auth: AuthBundle): request.Test {
  const h = bearer(auth.raw);
  const bare = stripBearer(h) ?? h;
  return req
    .set('Authorization', h)
    .set('authorization', h)
    .set('x-access-token', bare)
    .set('X-Access-Token', bare)
    .set('x-auth-token', bare)
    .set('X-Auth-Token', bare);
}

async function registerAndLogin(agent: AgentLike, email: string, username: string): Promise<AuthBundle> {
  await agent
    .post('/api/register')
    .send({ email, username, password: 'pass123' })
    .expect((r) => { if (![200, 201].includes(r.status)) throw new Error('register failed: ' + r.status); });

  const login = await agent
    .post('/api/login')
    .send({ email, password: 'pass123' })
    .expect((r) => { if (![200, 201].includes(r.status)) throw new Error('login failed: ' + r.status); });

  return extractAuth(login);
}

// =======================
// HTTP helpers with route fallbacks
// (Prioritaskan camelCase root '/api/...')
// =======================
async function tryPostWithAuth(agent: AgentLike, auth: AuthBundle, paths: string[], body: any) {
  const results: Array<{ path: string; status: number }> = [];
  for (const p of paths) {
    const res = await withAuth(agent.post(p), auth).send(body);
    results.push({ path: p, status: res.status });
    if (res.status >= 200 && res.status < 300) return res;
  }
  throw new Error(`POST failed on all paths: ${results.map(r => `${r.path}:${r.status}`).join(', ')}`);
}

async function tryGetWithAuth(agent: AgentLike, auth: AuthBundle, paths: string[], query?: Record<string, any>) {
  const results: Array<{ path: string; status: number }> = [];
  for (const p of paths) {
    const req = withAuth(agent.get(p), auth);
    if (query) Object.entries(query).forEach(([k, v]) => req.query({ [k]: v as any }));
    const res = await req;
    results.push({ path: p, status: res.status });
    if (res.status >= 200 && res.status < 300) return res;
  }
  throw new Error(`GET failed on all paths: ${results.map(r => `${r.path}:${r.status}`).join(', ')}`);
}

describe('Chat E2E', () => {
  let app: INestApplication;
  let mongod: MongoMemoryServer;

  beforeAll(async () => {
    jest.setTimeout(60_000);

    // Penting: set env SEBELUM import ChatModule/AuthModule
    process.env.JWT_SECRET = process.env.JWT_SECRET || 'dev_secret';
    jest.resetModules();

    // Import modul secara dinamis agar baca env yang baru diset
    const { AuthModule } = await import('../auth/auth.module');
    const { ProfileModule } = await import('../profile/profile.module');
    const { ChatModule } = await import('../chat/chat.module');

    // Mongo in-memory
    mongod = await MongoMemoryServer.create();
    const uri = mongod.getUri();

    const mod = await Test.createTestingModule({
      imports: [
        MongooseModule.forRoot(uri),
        AuthModule,
        ProfileModule,
        ChatModule,
      ],
    }).compile();

    app = mod.createNestApplication();
    app.setGlobalPrefix('api');
    app.useGlobalPipes(new ValidationPipe({ whitelist: true, transform: true }));
    await app.init();
  });

  afterAll(async () => {
    await app.close();
    await mongod.stop();
  });

  it('A kirim → B buka (delivered) → B markRead (read) → unread berubah', async () => {
    const http = app.getHttpServer();
    const agentA: AgentLike = request.agent(http);
    const agentB: AgentLike = request.agent(http);

    // Daftar + login A & B
    const authA = await registerAndLogin(agentA, 'alice@test.dev', 'alice');
    const authB = await registerAndLogin(agentB, 'bob@test.dev', 'bob');

    // Ambil userId langsung dari JWT payload
    const aId = getUserIdFromToken(authA.raw);
    const bId = getUserIdFromToken(authB.raw);

    // A kirim pesan ke B
    const send = await tryPostWithAuth(
      agentA,
      authA,
      ['/api/sendMessage', '/api/chat/send-message', '/api/chat/send'],
      { toUserId: bId, body: 'Halo dari A' },
    );
    expect(send.status).toBeGreaterThanOrEqual(200);
    expect(send.status).toBeLessThan(300);
    expect(send.body?.id || send.body?._id).toBeTruthy();

    // unreadCount B sebelum baca -> 1
    const unreadB1 = await tryGetWithAuth(
      agentB,
      authB,
      ['/api/unreadCount', '/api/chat/unread-count'],
    );
    expect(unreadB1.status).toBe(200);
    expect(unreadB1.body?.unread ?? unreadB1.body?.total).toBe(1);

    // B buka viewMessages (peerId A) -> status jadi delivered
    const vm = await tryGetWithAuth(
      agentB,
      authB,
      ['/api/viewMessages', '/api/chat/view-messages'],
      { peerId: aId, page: 1, limit: 50 },
    );
    expect(vm.status).toBe(200);
    const list = vm.body?.data || [];
    expect(list.length).toBeGreaterThan(0);
    const last = list[list.length - 1];
    expect(last.status === 'delivered' || !!last.deliveredAt).toBeTruthy();

    const convId = vm.body?.conversationId;
    expect(convId).toBeTruthy();

    // B markRead
    const mr = await tryPostWithAuth(
      agentB,
      authB,
      ['/api/markRead', '/api/chat/mark-read'],
      { conversationId: convId },
    );
    expect(mr.status).toBe(200);
    expect((mr.body?.updated ?? 0) >= 1).toBeTruthy();

    // unreadCount B sesudah baca -> 0
    const unreadB2 = await tryGetWithAuth(
      agentB,
      authB,
      ['/api/unreadCount', '/api/chat/unread-count'],
    );
    expect(unreadB2.status).toBe(200);
    expect(unreadB2.body?.unread ?? unreadB2.body?.total).toBe(0);

    // A melihat pesan yang dia kirim seharusnya sudah read
    const vmA = await tryGetWithAuth(
      agentA,
      authA,
      ['/api/viewMessages', '/api/chat/view-messages'],
      { peerId: bId },
    );
    expect(vmA.status).toBe(200);
    const listA = vmA.body?.data || [];
    expect(listA.length).toBeGreaterThan(0);
    const lastA = listA[listA.length - 1];
    expect(lastA.status === 'read' || !!lastA.readAt).toBeTruthy();
  });
});
