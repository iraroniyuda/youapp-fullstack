import { MessageEvent } from '@nestjs/common';
import { Test } from '@nestjs/testing';
import { NotificationsService } from './notifications.service';

describe('NotificationsService', () => {
  let svc: NotificationsService;

  // Mock RMQ supaya nggak nyentuh network; kita gak assert call-nya (fokus ke SSE)
  const rmq = {
    emit: jest.fn().mockReturnValue({
      toPromise: () => Promise.resolve(undefined),
    }),
  };

  beforeEach(async () => {
    const mod = await Test.createTestingModule({
      providers: [
        NotificationsService,
        { provide: 'RMQ_NOTIFIER', useValue: rmq },
      ],
    }).compile();

    svc = mod.get(NotificationsService);
    jest.clearAllMocks();
  });

  it('emits SSE on notifyNewMessage to subscribed user', (done) => {
    const userId = 'u-1';
    const payload = { conversationId: 'c1', fromUser: 'u-2', body: 'hi', at: new Date() };

    const sub = svc.subscribe(userId).subscribe((evt: MessageEvent) => {
      try {
        expect(evt.type).toBe('chat.new-message');
        expect(evt.data).toMatchObject({ conversationId: 'c1', fromUser: 'u-2', body: 'hi' });
        sub.unsubscribe();
        done();
      } catch (e) {
        sub.unsubscribe();
        done(e);
      }
    });

    svc.notifyNewMessage(userId, payload);
  }, 1000);

  it('emits SSE on notifyRead to subscribed user', (done) => {
    const userId = 'u-1';
    const payload = { conversationId: 'c1', by: 'u-2', at: new Date() };

    const sub = svc.subscribe(userId).subscribe((evt: MessageEvent) => {
      try {
        expect(evt.type).toBe('message.read');
        expect(evt.data).toMatchObject({ conversationId: 'c1', by: 'u-2' });
        sub.unsubscribe();
        done();
      } catch (e) {
        sub.unsubscribe();
        done(e);
      }
    });

    svc.notifyRead(userId, payload);
  }, 1000);
});
