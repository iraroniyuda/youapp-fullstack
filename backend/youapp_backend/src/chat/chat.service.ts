import {
  BadRequestException,
  ForbiddenException,
  Injectable,
  NotFoundException,
} from '@nestjs/common';
import { InjectModel } from '@nestjs/mongoose';
import { Model, Types } from 'mongoose';
import { NotificationsService } from '../notifications/notifications.service';
import { Profile, ProfileDocument } from '../profile/entities/profile.schema';
import { User, UserDocument } from '../users/entities/user.schema';
import { Conversation, ConversationDocument } from './entities/conversation.schema';
import { Message, MessageDocument } from './entities/message.schema';

@Injectable()
export class ChatService {
  constructor(
    @InjectModel(Conversation.name) private convModel: Model<ConversationDocument>,
    @InjectModel(Message.name) private msgModel: Model<MessageDocument>,
    @InjectModel(User.name) private userModel: Model<UserDocument>,
    @InjectModel(Profile.name) private profileModel: Model<ProfileDocument>,
    private notifier: NotificationsService,
  ) {}

  private asStrId(x: any): string | null {
    if (!x) return null;
    if (typeof x === 'string') return x;
    if (x instanceof Types.ObjectId) return x.toHexString();
    if (typeof x.toString === 'function') return String(x);
    return null;
  }

  private orderedPair(a: string, b: string): [string, string] {
    const A = this.asStrId(a)!;
    const B = this.asStrId(b)!;
    return [A, B].sort() as [string, string];
  }

  async findOrCreateConv(a: string, b: string) {
    const [x, y] = this.orderedPair(a, b);
    let conv = await this.convModel
      .findOne({ participants: { $all: [x, y], $size: 2 } })
      .exec();

    if (!conv) {
      conv = await this.convModel.create({
        participants: [x, y],
        lastMessageAt: new Date(),
      });
    }
    return conv;
  }

  async sendMessage(fromUser: string, toUser: string, body: string) {
    const f = this.asStrId(fromUser);
    const t = this.asStrId(toUser);
    if (!f || !Types.ObjectId.isValid(f) || !t || !Types.ObjectId.isValid(t)) {
      throw new BadRequestException('Invalid user id(s)');
    }
    const text = (body ?? '').trim();
    if (!text) throw new BadRequestException('Message body is required');

    const conv = await this.findOrCreateConv(f, t);
    const now = new Date();

    const msg = await this.msgModel.create({
      conversationId: conv._id as Types.ObjectId, 
      fromUser: f,
      toUser: t,
      body: text,
      status: 'sent',
      sentAt: now,
    });

    await this.convModel.updateOne(
      { _id: conv._id },
      { $set: { lastMessageAt: now } },
    );

    await this.notifier.notifyNewMessage(t, {
      conversationId: this.asStrId(conv._id)!,
      fromUser: f,
      body: text,
      at: now,
    });

    return msg.toJSON();
  }


  private async markDeliveredFor(me: string, convId: string) {
    const convObjectId = new Types.ObjectId(convId);
    const now = new Date();
    const res = await this.msgModel.updateMany(
      {
        conversationId: convObjectId,
        toUser: me,
        deliveredAt: { $exists: false },
        readAt: { $exists: false },
      },
      { $set: { deliveredAt: now, status: 'delivered' } },
    );


    if ((res.modifiedCount ?? 0) > 0) {
      const conv = await this.convModel.findById(convId).lean().exec();
      if (conv) {
        const parts: string[] = Array.isArray(conv.participants)
          ? conv.participants.map((x: any) => String(x))
          : [];
        const peerId = parts.find((x) => x !== me);
        if (peerId) {
          await this.notifier.notifyDelivered(peerId, { conversationId: convId, by: me, at: now });
        }
      }
    }
  }

  async viewMessages(
    me: string,
    q: { peerId?: string; conversationId?: string; page?: number; limit?: number },
  ) {
    const myId = this.asStrId(me);
    if (!myId) throw new BadRequestException('Invalid auth user');

    const page = Math.max(1, q.page ?? 1);
    const limit = Math.min(100, Math.max(1, q.limit ?? 20));
    const skip = (page - 1) * limit;

    let convId: string;

    if (q.conversationId && String(q.conversationId).trim() !== '') {
      const conv = await this.convModel.findById(q.conversationId).lean().exec();
      if (!conv) throw new NotFoundException('Conversation not found');

      const parts = Array.isArray(conv.participants)
        ? conv.participants.map((x: any) => this.asStrId(x)).filter((x): x is string => !!x)
        : [];
      if (!parts.includes(myId)) throw new ForbiddenException('Not a participant of this conversation');

      convId = this.asStrId(conv._id)!;
    } else {
      const peer = this.asStrId(q.peerId);
      if (!peer) throw new BadRequestException('peerId or conversationId required');
      const conv = await this.findOrCreateConv(myId, peer);
      convId = this.asStrId(conv._id)!;
    }


    await this.markDeliveredFor(myId, convId);

    const convObjectId = new Types.ObjectId(convId);
    const [items, total] = await Promise.all([
      this.msgModel
        .find({ conversationId: convObjectId })
        .sort({ createdAt: -1 })
        .skip(skip)
        .limit(limit)
        .lean()
        .exec(),
      this.msgModel.countDocuments({ conversationId: convObjectId }),
    ]);

    return { data: items.reverse(), page, limit, total, conversationId: convId };
  }

  async markRead(me: string, conversationId: string) {
    const myId = this.asStrId(me)!;

    const conv = await this.convModel.findById(conversationId).lean().exec();
    if (!conv) throw new NotFoundException('Conversation not found');

    const parts = Array.isArray(conv.participants)
      ? conv.participants.map((x: any) => this.asStrId(x)).filter(Boolean)
      : [];
    if (!parts.includes(myId)) throw new ForbiddenException('Not a participant of this conversation');

    const convObjectId = new Types.ObjectId(conversationId);
    const now = new Date();

    const res = await this.msgModel.updateMany(
      {
        conversationId: convObjectId,
        toUser: myId,
        readAt: { $exists: false },
      },
      { $set: { readAt: now, deliveredAt: now, status: 'read' } },
    );

    // ⬇️ NEW: kirim notif read ke peer (bukan saya)
    const peerId = parts.find(x => x !== myId)!;
    await this.notifier.notifyRead(peerId, { conversationId, by: myId, at: now });

    return { updated: res.modifiedCount ?? 0 };
  }


  async unreadCount(me: string) {
    const myId = this.asStrId(me)!;

    const convs = await this.convModel
      .find({ participants: myId })
      .select({ _id: 1 })
      .lean()
      .exec();

    let total = 0;
    let threads = 0;

    for (const c of convs) {
      const cid = new Types.ObjectId(c._id);
      const cnt = await this.msgModel.countDocuments({
        conversationId: cid,
        toUser: myId,
        readAt: { $exists: false },
      });
      if (cnt > 0) {
        threads += 1;
        total += cnt;
      }
    }

    return { unread: total, threads };
  }

  async listConversations(me: string) {
    const myId = this.asStrId(me)!;

    const convs = await this.convModel
      .find({ participants: myId })
      .sort({ lastMessageAt: -1 })
      .lean()
      .exec();

    const peerIds = convs
      .map((c: any) => (Array.isArray(c.participants) ? c.participants.map((x: any) => this.asStrId(x)) : []))
      .map((arr) => arr.find((x) => x && x !== myId))
      .filter(Boolean) as string[];

    const [users, profiles] = await Promise.all([
      this.userModel.find({ _id: { $in: peerIds } }).lean().exec(),
      this.profileModel.find({ userId: { $in: peerIds } }).lean().exec(),
    ]);

    const byUser = new Map(users.map((u: any) => [this.asStrId(u._id)!, u]));
    const byProfile = new Map(profiles.map((p: any) => [this.asStrId(p.userId)!, p]));

    const lastByConv = new Map<string, any>();
    const unreadByConv = new Map<string, number>();

    for (const c of convs) {
      const cidStr = this.asStrId(c._id)!;
      const cidObj = new Types.ObjectId(cidStr);

      const last = await this.msgModel
        .findOne({ conversationId: cidObj })
        .sort({ createdAt: -1 })
        .lean()
        .exec();
      if (last) lastByConv.set(cidStr, last);

      const cnt = await this.msgModel.countDocuments({
        conversationId: cidObj,
        toUser: myId,
        readAt: { $exists: false },
      });
      unreadByConv.set(cidStr, cnt);
    }

    return convs.map((c: any) => {
      const cid = this.asStrId(c._id)!;
      const parts = Array.isArray(c.participants)
        ? c.participants.map((x: any) => this.asStrId(x)).filter(Boolean)
        : [];
      const peerId = parts.find((x) => x !== myId)!;

      const u = byUser.get(peerId) || {};
      const p = byProfile.get(peerId) || {};
      const last = lastByConv.get(cid);
      const unread = unreadByConv.get(cid) ?? 0;

      return {
        id: cid,
        peer: {
          id: peerId,
          username: u.username,
          displayName: p?.displayName ?? u.username,
          avatarUrl: p?.avatarUrl ?? null,
        },
        last: last
          ? {
              id: this.asStrId(last._id),
              conversationId: this.asStrId(last.conversationId),
              fromUser: this.asStrId(last.fromUser),
              toUser: this.asStrId(last.toUser),
              body: last.body,
              createdAt: last.createdAt,
              status: last.status,
              sentAt: last.sentAt,           
              deliveredAt: last.deliveredAt,
              readAt: last.readAt,
            }
          : null,
        unread,
      };
    });
  }
}
