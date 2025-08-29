
import { OnModuleInit } from '@nestjs/common';
import { WebSocketGateway, WebSocketServer } from '@nestjs/websockets';
import { Server } from 'socket.io';

@WebSocketGateway({ cors: true })
export class NotificationsGateway implements OnModuleInit {
  @WebSocketServer() server: Server;
  onModuleInit() {
    console.log('Socket gateway init');
  }
  emitToUser(userId: string, event: string, payload: any) {
    this.server.to(`u:${userId}`).emit(event, payload);
  }
}
