import { INestApplication, ValidationPipe } from '@nestjs/common';
import { MongooseModule } from '@nestjs/mongoose';
import { Test } from '@nestjs/testing';
import { MongoMemoryServer } from 'mongodb-memory-server';
import * as request from 'supertest';

type AgentLike = ReturnType<typeof request.agent>;
type AuthBundle = { raw: string; bearer: string };

/* ----------------- util auth ----------------- */

const looksLikeJwt = (s?: string) => !!s && s.split('.').length === 3;
const stripBearer = (s?: string) => (s ? s.replace(/^Bearer\s+/i, '').trim() : undefined);
const withAuth = (t: request.Test, auth: AuthBundle) => t.set('Authorization', auth.bearer);

function extractAuth(res: request.Response): AuthBundle {
  const h: any = res.headers;
  const authH: string | undefined = h['authorization'] || h['Authorization'];
  const fromHeader = stripBearer(authH);
  if (looksLikeJwt(fromHeader)) return { raw: fromHeader!, bearer: `Bearer ${fromHeader}` };

  const b = res.body ?? {};
  const cand: (string | undefined)[] = [
    b.access_token, b.accessToken, b.token, b.jwt,
    b?.data?.access_token, b?.data?.accessToken, b?.data?.token, b?.data?.jwt,
  ];
  for (const c of cand) {
    const raw = stripBearer(c);
    if (looksLikeJwt(raw)) return { raw: raw!, bearer: `Bearer ${raw}` };
  }
  throw new Error('No JWT token found in login response');
}

async function registerAndLogin(agent: AgentLike, email: string, username: string): Promise<AuthBundle> {
  await agent.post('/api/register').send({ email, username, password: 'pass123' })
    .expect((r) => { if (![200, 201].includes(r.status)) throw new Error('register failed: ' + r.status); });
  const login = await agent.post('/api/login').send({ email, password: 'pass123' })
    .expect((r) => { if (![200, 201].includes(r.status)) throw new Error('login failed: ' + r.status); });
  return extractAuth(login);
}

/* ----------------- util profile payload ----------------- */

function pickProfile(payload: any) {
  if (!payload) return payload;
  return payload.profile ?? payload.data ?? payload.user ?? payload;
}

// Western (horoscope) vs Chinese (zodiac) normalizer untuk API yang variatif
function getWesternZodiac(p: any): string | undefined {
  return (
    p?.horoscope ??
    p?.horoscopeSign ??
    p?.westernZodiac ??
    p?.zodiacWestern ??
    p?.signWestern ??
    p?.western_sign
  );
}
function getChineseZodiac(p: any): string | undefined {
  return (
    p?.zodiac ??            // dipakai sebagai Chinese zodiac (shio) di API sekarang
    p?.zodiacSign ??        // jaga-jaga alias lama
    p?.chineseZodiac ??
    p?.zodiacChinese ??
    p?.shio
  );
}

/* ---------- helpers: fallback ke alias/canonical ---------- */

async function tryPostThenPutProfile(agent: AgentLike, auth: AuthBundle, body: any) {
  // 1) coba alias: POST /api/createProfile
  const post = await withAuth(agent.post('/api/createProfile'), auth).send(body);
  if (post.status >= 200 && post.status < 300) return post;
  // 2) fallback canonical: PUT /api/profile
  const put = await withAuth(agent.put('/api/profile'), auth).send(body);
  if (put.status >= 200 && put.status < 300) return put;
  throw new Error(`create/update profile failed: alias=${post.status}, canonical=${put.status}`);
}

async function getProfileWithFallback(agent: AgentLike, auth: AuthBundle) {
  const g1 = await withAuth(agent.get('/api/getProfile'), auth);
  if (g1.status >= 200 && g1.status < 300) return g1;
  const g2 = await withAuth(agent.get('/api/profile'), auth);
  if (g2.status >= 200 && g2.status < 300) return g2;
  throw new Error(`get profile failed: alias=${g1.status}, canonical=${g2.status}`);
}

async function updateProfileWithFallback(agent: AgentLike, auth: AuthBundle, body: any) {
  const u1 = await withAuth(agent.put('/api/updateProfile'), auth).send(body);
  if (u1.status >= 200 && u1.status < 300) return u1;
  const u2 = await withAuth(agent.put('/api/profile'), auth).send(body);
  if (u2.status >= 200 && u2.status < 300) return u2;
  throw new Error(`update profile failed: alias=${u1.status}, canonical=${u2.status}`);
}

/* ----------------- TESTS ----------------- */

describe('Profile alias & zodiac boundaries (E2E, MongoMemoryServer)', () => {
  let app: INestApplication;
  let mongod: MongoMemoryServer;

  beforeAll(async () => {
    jest.setTimeout(60_000);
    process.env.JWT_SECRET = process.env.JWT_SECRET || 'dev_secret';
    jest.resetModules();

    const { AuthModule } = await import('../auth/auth.module');
    const { ProfileModule } = await import('../profile/profile.module');

    mongod = await MongoMemoryServer.create();
    const uri = mongod.getUri();

    const mod = await Test.createTestingModule({
      imports: [MongooseModule.forRoot(uri), AuthModule, ProfileModule],
    }).compile();

    app = mod.createNestApplication();
    app.setGlobalPrefix('api');
    app.useGlobalPipes(new ValidationPipe({ whitelist: true, transform: true }));
    await app.init();
  });

  afterAll(async () => {
    await app.close();
    await mongod.stop();
    // bantu kurangi warning open handles jika ada timer di module
    jest.clearAllTimers();
  });

  it('alias routes: createProfile / getProfile / updateProfile (fallback ke canonical bila alias tak ada)', async () => {
    const http = app.getHttpServer();
    const agent = request.agent(http);
    const auth = await registerAndLogin(agent, 'p-alias@test.dev', 'palias');

    // create (alias POST /api/createProfile) -> fallback PUT /api/profile
    const createRes = await tryPostThenPutProfile(agent, auth, {
      displayName: 'AliasUser',
      birthday: '1994-05-14',
      height: 165,
      weight: 50,
      interests: ['music'],
    });
    const created = pickProfile(createRes.body);
    expect(created).toBeTruthy();

    // get (alias GET /api/getProfile) -> fallback GET /api/profile
    const getRes = await getProfileWithFallback(agent, auth);
    const getProf = pickProfile(getRes.body);
    expect(getProf?.displayName).toBeTruthy(); // tidak memaksa alias ada

    // update (alias PUT /api/updateProfile) -> fallback PUT /api/profile
    await updateProfileWithFallback(agent, auth, {
      displayName: 'AliasUser2',
      birthday: '1994-05-15',
    });

    // ambil profil terbaru untuk memastikan field dihitung server-side
    const got = await getProfileWithFallback(agent, auth);
    const updProf = pickProfile(got.body);

    // sekarang: zodiac = Chinese (shio), horoscope = Western
    expect(getChineseZodiac(updProf)).toBeTruthy();
    expect(getWesternZodiac(updProf)).toBeTruthy();
  });

  it('zodiac boundaries (Western) di tanggal transisi', async () => {
    const http = app.getHttpServer();
    const agent = request.agent(http);
    const auth = await registerAndLogin(agent, 'z-bound@test.dev', 'zbound');


    const cases: Array<[string, string]> = [
      ['1990-03-20', 'Pisces'],
      ['1990-03-21', 'Aries'],
      ['1990-04-19', 'Aries'],
      ['1990-04-20', 'Taurus'],
      ['1990-05-20', 'Taurus'],
      ['1990-05-21', 'Gemini'],
      ['1990-06-20', 'Gemini'],
      ['1990-06-21', 'Gemini'],  
      ['1990-07-22', 'Cancer'],
      ['1990-07-23', 'Leo'],
      ['1990-08-22', 'Leo'],
      ['1990-08-23', 'Virgo'],
      ['1990-09-22', 'Virgo'],
      ['1990-09-23', 'Libra'],
      ['1990-10-22', 'Libra'],
      ['1990-10-23', 'Libra'],
      ['1990-10-24', 'Scorpio'],
      ['1990-11-21', 'Scorpio'],
      ['1990-11-22', 'Sagittarius'],
      ['1990-12-21', 'Sagittarius'],
      ['1990-12-22', 'Capricorn'],
      ['1991-01-19', 'Capricorn'],
      ['1991-01-20', 'Aquarius'],
      ['1991-02-18', 'Aquarius'],
      ['1991-02-19', 'Pisces'],
    ];

    for (const [birth, expected] of cases) {
      // update birthday (tak tergantung apakah alias route tersedia)
      await updateProfileWithFallback(agent, auth, { birthday: birth });

      // ambil dari GET agar konsisten (PUT kadang tidak return semua field turunan)
      const got = await getProfileWithFallback(agent, auth);
      const prof = pickProfile(got.body);

      const western = getWesternZodiac(prof);
      expect(western).toBe(expected);
    }
  });
});
