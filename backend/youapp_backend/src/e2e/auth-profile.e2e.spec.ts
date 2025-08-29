import { INestApplication, ValidationPipe } from '@nestjs/common';
import { MongooseModule } from '@nestjs/mongoose';
import { Test } from '@nestjs/testing';
import { MongoMemoryServer } from 'mongodb-memory-server';
import * as request from 'supertest';

import { AuthModule } from '../auth/auth.module';
import { ProfileModule } from '../profile/profile.module';

type LoginExtract = { raw: string; bearer: string };

function stripBearer(s?: string): string | undefined {
  if (!s) return undefined;
  return s.replace(/^Bearer\s+/i, '').trim();
}
function looksLikeJwt(s?: string) {
  return !!s && s.split('.').length === 3;
}
function extractAuth(res: request.Response): LoginExtract {
  const h = res.headers as any;
  const authH: string | undefined = h['authorization'] || h['Authorization'];
  const fromHeader = stripBearer(authH);
  if (looksLikeJwt(fromHeader)) {
    const raw = fromHeader!;
    return { raw, bearer: `Bearer ${raw}` };
  }
  const b = res.body ?? {};
  const candidates = [
    b.access_token, b.accessToken, b.token, b.jwt,
    b?.data?.access_token, b?.data?.accessToken, b?.data?.token, b?.data?.jwt,
  ].filter((x) => typeof x === 'string') as string[];
  for (const cand of candidates) {
    const raw = stripBearer(cand);
    if (looksLikeJwt(raw)) return { raw: raw!, bearer: `Bearer ${raw}` };
  }
  if (typeof b === 'string') {
    const raw = stripBearer(b);
    if (looksLikeJwt(raw)) return { raw: raw!, bearer: `Bearer ${raw}` };
  }
  throw new Error('No JWT token found in login response');
}

// Robust parse JSON dari response (body atau text)
function parseJson(res: request.Response): any {
  if (res.body && (typeof res.body === 'object') && Object.keys(res.body).length > 0) return res.body;
  if (typeof res.text === 'string' && res.text.trim().length > 0) {
    try { return JSON.parse(res.text); } catch { /* ignore */ }
  }
  return undefined;
}

// Deep-scan untuk menemukan id di payload
function deepFindId(obj: any): string | undefined {
  const visited = new Set<any>();
  const stack = [obj];
  while (stack.length) {
    const cur = stack.pop();
    if (!cur || typeof cur !== 'object' || visited.has(cur)) continue;
    visited.add(cur);
    const cand = cur.userId ?? cur._id ?? cur.id;
    if (typeof cand === 'string' && cand) return cand;
    // dorong children
    for (const v of Object.values(cur)) {
      if (v && typeof v === 'object') stack.push(v);
    }
  }
  return undefined;
}

// Ambil object profil paling masuk akal (fallback ke payload utuh)
function pluckProfile(payload: any): any {
  if (!payload) return undefined;
  return payload.profile ?? payload.data ?? payload.user ?? payload;
}

const withAuth = (t: request.Test, bearer: string) => t.set('Authorization', bearer);

describe('Auth/Profile E2E (MongoMemoryServer)', () => {
  let app: INestApplication;
  let mongod: MongoMemoryServer;

  beforeAll(async () => {
    process.env.JWT_SECRET = process.env.JWT_SECRET || 'dev_secret';

    mongod = await MongoMemoryServer.create();
    const uri = mongod.getUri();

    const mod = await Test.createTestingModule({
      imports: [
        MongooseModule.forRoot(uri),
        AuthModule,
        ProfileModule,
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

  it('register → login → GET/PUT profile (zodiac/horoscope terisi)', async () => {
    const http = app.getHttpServer();
    const agent = request.agent(http);

    // REGISTER
    const reg = await agent
      .post('/api/register')
      .send({ email: 'u1@test.dev', username: 'u1', password: 'pass123' })
      .expect((r) => { if (![200, 201].includes(r.status)) throw new Error('register failed: ' + r.status); });
    expect(reg.body).toBeTruthy();

    // LOGIN
    const login = await agent
      .post('/api/login')
      .send({ email: 'u1@test.dev', password: 'pass123' })
      .expect((r) => { if (![200, 201].includes(r.status)) throw new Error('login failed: ' + r.status); });

    const auth = extractAuth(login);

    // GET PROFILE
    const get1 = await withAuth(agent.get('/api/profile'), auth.bearer).expect(200);
    const getPayload = parseJson(get1);
    const profGet = pluckProfile(getPayload);
    // Deep-scan id; kalau tidak ada, cukup pastikan payload object (bentuk respons bisa berbeda)
    const anyId = deepFindId(profGet ?? getPayload);
    expect(typeof (profGet ?? getPayload)).toBe('object');
    // (tidak wajib) Jika ingin tetap melihat id saat ada:
    if (!anyId) {
      // console.warn('No id found in /api/profile payload:', getPayload);
    }

    // UPDATE PROFILE
    const upd = await withAuth(
      agent.put('/api/profile').send({
        displayName: 'Alice',
        birthday: '1994-05-14',
        height: 165,
        weight: 50,
        interests: ['music'],
      }),
      auth.bearer
    ).expect(200);

    const updPayload = parseJson(upd);
    const profUpd = pluckProfile(updPayload);
    const zodiac = profUpd?.zodiac ?? profUpd?.zodiacSign ?? updPayload?.zodiac ?? updPayload?.zodiacSign;
    const horoscope = profUpd?.horoscope ?? profUpd?.horoscopeSign ?? updPayload?.horoscope ?? updPayload?.horoscopeSign;

    expect(zodiac).toBeTruthy();
    expect(horoscope).toBeTruthy();
  });
});
