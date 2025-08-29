
import { Injectable, OnModuleInit } from '@nestjs/common';
import { RmqService } from './rabbitmq.provider';
import { NotificationsGateway } from './socket.gateway';

@Injectable()
export class NotificationsConsumer implements OnModuleInit {
  constructor(private rmq: RmqService, private gateway: NotificationsGateway) {}
  async onModuleInit() {
    await this.rmq.consume((ev) => {
      if (ev.type === 'NEW_MESSAGE') {
        this.gateway.emitToUser(ev.toUserId, 'message', {
          conversationId: ev.convId, content: ev.content, messageId: ev.messageId,
        });
      }
    });
  }
}
