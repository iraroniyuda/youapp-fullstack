import { Controller, Logger, MessageEvent, Query, Sse } from '@nestjs/common';
import { JwtService } from '@nestjs/jwt';
import { Observable } from 'rxjs';
import { NotificationsService } from './notifications.service';

@Controller()
export class NotificationsController {
  private log = new Logger(NotificationsController.name);
  constructor(
    private readonly notifier: NotificationsService,
    private readonly jwt: JwtService,
  ) {}

  // SSE endpoint: /api/stream?token=<jwt>
  @Sse('stream')
  stream(@Query('token') token?: string): Observable<MessageEvent> {
    if (!token) {
      this.log.warn('SSE: missing token');
      return new Observable<MessageEvent>((sub) => sub.complete());
    }
    try {
      const payload: any = this.jwt.verify(token, {
        secret: process.env.JWT_SECRET || 'dev_secret',
      });
      const userId = String(payload.sub);
      return this.notifier.subscribe(userId);
    } catch (e) {
      this.log.warn('SSE: invalid token');
      return new Observable<MessageEvent>((sub) => sub.complete());
    }
  }
}
