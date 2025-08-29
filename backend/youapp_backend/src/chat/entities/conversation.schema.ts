import { Prop, Schema, SchemaFactory } from '@nestjs/mongoose';
import { HydratedDocument, SchemaTypes } from 'mongoose';

@Schema({
  collection: 'conversations',
  timestamps: true,
  toJSON: {
    versionKey: false,
    transform(_doc, ret) {
      ret.id = ret._id;
      delete ret._id;
    },
  },
})
export class Conversation {
  @Prop({ type: [String], required: true, index: true })
  participants: string[]; // [userAId, userBId] (string)

  @Prop({ type: Date, default: Date.now, index: true })
  lastMessageAt: Date;

  // unread per user: { "<userId>": <count> }
  @Prop({ type: SchemaTypes.Map, of: Number, default: {} })
  unreadBy: Map<string, number>;
}

export type ConversationDocument = HydratedDocument<Conversation>;
export const ConversationSchema = SchemaFactory.createForClass(Conversation);


ConversationSchema.index({ participants: 1, lastMessageAt: -1 });
