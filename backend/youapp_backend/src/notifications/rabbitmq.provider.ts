import { Injectable, OnModuleInit } from '@nestjs/common';
import * as amqp from 'amqplib';

@Injectable()
export class RmqService implements OnModuleInit {
  private ch?: amqp.Channel;
  private conn?: amqp.Connection;
  private ready = false;

  async onModuleInit() {
    await this.connectWithRetry();
  }

  private async connectWithRetry(attempts = 15, delayMs = 2000) {
    const url = process.env.RABBITMQ_URL || 'amqp://localhost:5672';
    for (let i = 1; i <= attempts; i++) {
      try {
        this.conn = await amqp.connect(url);
        this.ch = await this.conn.createChannel();
        await this.ch.assertQueue('message_events', { durable: true });
        this.ready = true;
        return;
      } catch (e) {
        await new Promise((r) => setTimeout(r, delayMs));
      }
    }
    this.ready = false;
  }

  async publish(payload: string) {
    if (!this.ready || !this.ch) return;
    this.ch.sendToQueue('message_events', Buffer.from(payload), {
      persistent: true,
    });
  }

  async consume(cb: (payload: any) => void) {
    if (!this.ready || !this.ch) {
      await this.connectWithRetry(); 
    }
    if (!this.ready || !this.ch) return; 
    await this.ch.consume('message_events', (m) => {
      if (!m) return;
      try {
        const data = JSON.parse(m.content.toString());
        cb(data);
      } finally {
        this.ch!.ack(m);
      }
    });
  }
}
