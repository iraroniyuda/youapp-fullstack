import { Inject, Injectable, Logger, MessageEvent } from '@nestjs/common';
import { ClientProxy } from '@nestjs/microservices';
import { Observable, Subject } from 'rxjs';

@Injectable()
export class NotificationsService {
  private log = new Logger(NotificationsService.name);


  private streams = new Map<string, Subject<MessageEvent>>();

  constructor(@Inject('RMQ_NOTIFIER') private readonly rmq: ClientProxy) {}

  subscribe(userId: string): Observable<MessageEvent> {
    let s = this.streams.get(userId);
    if (!s) {
      s = new Subject<MessageEvent>();
      this.streams.set(userId, s);
      this.log.debug(`SSE subscribe: ${userId}`);
    }
    return s.asObservable();
  }

  private emitSse(userId: string, type: string, data: any) {
    const s = this.streams.get(userId);
    if (!s) return;
    s.next({ type, data });
  }

  private async emitRmq(pattern: string, data: any) {
    try {
      this.rmq.emit(pattern, data).toPromise().catch(() => {});
    } catch (_) {}
  }

  notifyNewMessage(toUserId: string, payload: { conversationId: string; fromUser: string; body: string; at: Date }) {
    this.emitSse(toUserId, 'chat.new-message', payload);
    this.emitRmq('chat.new-message', { toUserId, ...payload });
    this.log.log(`Emitted chat.new-message -> to=${toUserId}`);
  }


  notifyDelivered(toUserId: string, payload: { conversationId: string; by: string; at: Date }) {
    this.emitSse(toUserId, 'messages.delivered', payload);
    this.emitRmq('messages.delivered', { toUserId, ...payload });
    this.log.log(`Emitted messages.delivered -> to=${toUserId}`);
  }

  notifyRead(toUserId: string, payload: { conversationId: string; by: string; at: Date }) {
    this.emitSse(toUserId, 'message.read', payload);
    this.emitRmq('message.read', { toUserId, ...payload });
    this.log.log(`Emitted message.read -> to=${toUserId}`);
  }
}
