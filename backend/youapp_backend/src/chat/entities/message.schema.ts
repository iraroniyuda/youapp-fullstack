import { Prop, Schema, SchemaFactory } from '@nestjs/mongoose';
import { Document, Types } from 'mongoose';

@Schema({ timestamps: true })
export class Message {
  @Prop({ type: Types.ObjectId, ref: 'Conversation', index: true })
  conversationId: Types.ObjectId;

  @Prop({ type: String, index: true })
  fromUser: string;

  @Prop({ type: String, index: true })
  toUser: string;

  @Prop({ type: String, trim: true })
  body: string;

  // Status lifecycle ala WA
  @Prop({ type: String, enum: ['sent', 'delivered', 'read'], default: 'sent', index: true })
  status: 'sent' | 'delivered' | 'read';

  @Prop({ type: Date, default: Date.now })
  sentAt: Date;

  @Prop({ type: Date })
  deliveredAt?: Date;

  @Prop({ type: Date })
  readAt?: Date;
}
export type MessageDocument = Message & Document;
export const MessageSchema = SchemaFactory.createForClass(Message);

// Index untuk query timeline & unread
MessageSchema.index({ conversationId: 1, createdAt: 1 });
MessageSchema.index({ toUser: 1, readAt: 1 });
