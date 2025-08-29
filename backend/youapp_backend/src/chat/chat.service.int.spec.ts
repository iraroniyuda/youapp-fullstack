// src/chat/chat.service.int.spec.ts
import { MongooseModule, getConnectionToken, getModelToken } from '@nestjs/mongoose';
import { Test } from '@nestjs/testing';
import { MongoMemoryServer } from 'mongodb-memory-server';
import { Connection, Model, Types } from 'mongoose';

import { ChatService } from './chat.service';
import { Conversation, ConversationSchema } from './entities/conversation.schema';
import { Message, MessageSchema } from './entities/message.schema';

import { NotificationsService } from 'src/notifications/notifications.service';
import { User, UserSchema } from '../auth/entities/user.schema';
import { Profile, ProfileSchema } from '../profile/entities/profile.schema';

type UserDoc = any;
type ProfileDoc = any;

describe('ChatService (integration, mongodb-memory-server)', () => {
  let mongod: MongoMemoryServer;
  let svc: ChatService;

  let Users: Model<UserDoc>;
  let Profiles: Model<ProfileDoc>;
  let conn: Connection;

  // stub notifier supaya tidak beneran publish RMQ
  const notifier = {
    notifyNewMessage: jest.fn(),
    notifyRead: jest.fn(),
    notifyDelivered: jest.fn(),
  };

  // helper seed: email unik per ObjectId
  const seedUser = async (id: Types.ObjectId, name: string) => {
    const suffix = id.toHexString().slice(-6);
    return Users.create({
      _id: id,
      email: `${name}+${suffix}@test.dev`,
      username: `${name}-${suffix}`,
      password: 'hashed',
      passwordHash: 'hashed',
    } as any);
  };

  const seedProfile = async (userId: Types.ObjectId, displayName: string) => {
    return Profiles.create({ userId, displayName } as any);
  };

  beforeAll(async () => {
    mongod = await MongoMemoryServer.create();
    const uri = mongod.getUri();

    const mod = await Test.createTestingModule({
      imports: [
        MongooseModule.forRoot(uri),
        MongooseModule.forFeature([
          { name: Conversation.name, schema: ConversationSchema },
          { name: Message.name, schema: MessageSchema },
          { name: User.name, schema: UserSchema },
          { name: Profile.name, schema: ProfileSchema },
        ]),
      ],
      providers: [
        ChatService,
        { provide: NotificationsService, useValue: notifier },
      ],
    }).compile();

    svc = mod.get(ChatService);
    Users = mod.get(getModelToken(User.name));
    Profiles = mod.get(getModelToken(Profile.name));
    conn = mod.get(getConnectionToken()); // ⬅️ koneksi Nest yang benar
  });

  afterAll(async () => {
    await conn.close();
    await mongod.stop();
  });

  beforeEach(async () => {
    jest.clearAllMocks();
    // ⬅️ bersihkan DB via koneksi Nest, bukan mongoose global
    await conn.dropDatabase();
  });

  it('sendMessage -> membuat conversation bila belum ada, status "sent", dan emit notifyNewMessage', async () => {
    const A = new Types.ObjectId();
    const B = new Types.ObjectId();
    await seedUser(A, 'alice');
    await seedUser(B, 'bob');

    const msg = await svc.sendMessage(A.toHexString(), B.toHexString(), 'hi');
    expect(msg.status).toBe('sent');
    expect(notifier.notifyNewMessage).toHaveBeenCalled();
  });

  it('viewMessages (oleh penerima) -> menandai delivered dan mengembalikan conversationId', async () => {
    const A = new Types.ObjectId();
    const B = new Types.ObjectId();
    await seedUser(A, 'alice');
    await seedUser(B, 'bob');

    await svc.sendMessage(A.toHexString(), B.toHexString(), 'hi');
    const res = await svc.viewMessages(B.toHexString(), {
      peerId: A.toHexString(),
      page: 1,
      limit: 50,
    });

    expect(res.conversationId).toBeTruthy();
    const last = res.data[res.data.length - 1];
    expect(last.toUser).toBe(B.toHexString());
    expect(last.deliveredAt).toBeTruthy();
  });

  it('markRead -> menandai read untuk semua pesan ke saya dan emit notifyRead ke peer', async () => {
    const A = new Types.ObjectId();
    const B = new Types.ObjectId();
    await seedUser(A, 'alice');
    await seedUser(B, 'bob');

    const sent = await svc.sendMessage(A.toHexString(), B.toHexString(), 'hi');
    const convId = String(sent.conversationId);

    const r = await svc.markRead(B.toHexString(), convId);
    expect(r.updated).toBeGreaterThan(0);
    expect(notifier.notifyRead).toHaveBeenCalled();
  });

  it('unreadCount -> menghitung total & threads yang ada unread', async () => {
    const A = new Types.ObjectId();
    const B = new Types.ObjectId();
    await seedUser(A, 'alice');
    await seedUser(B, 'bob');

    await svc.sendMessage(A.toHexString(), B.toHexString(), 'hi');
    const before = await svc.unreadCount(B.toHexString());
    expect(before.unread).toBe(1);
    expect(before.threads).toBe(1);

    const res = await svc.viewMessages(B.toHexString(), {
      peerId: A.toHexString(),
      page: 1,
      limit: 10,
    });
    await svc.markRead(B.toHexString(), res.conversationId);

    const after = await svc.unreadCount(B.toHexString());
    expect(after.unread).toBe(0);
    expect(after.threads).toBe(0);
  });

  it('listConversations -> mengembalikan peer info, last message & unread per conversation', async () => {
    const A = new Types.ObjectId();
    const B = new Types.ObjectId();
    await seedUser(A, 'alice');
    await seedUser(B, 'bob');
    await seedProfile(B, 'Bobby');

    await svc.sendMessage(A.toHexString(), B.toHexString(), 'hello');
    const list = await svc.listConversations(A.toHexString());

    expect(list).toHaveLength(1);
    const c = list[0];

    expect(c.peer.id).toBe(B.toHexString());
    expect(c.peer.displayName).toBe('Bobby');
    expect(c.last?.body).toBe('hello');
    expect(typeof c.unread).toBe('number');
  });
});
