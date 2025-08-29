import { Prop, Schema, SchemaFactory } from '@nestjs/mongoose';
import { Document } from 'mongoose';

@Schema({ timestamps: true })
export class User extends Document {
  @Prop({ unique: true, required: true, index: true })
  email: string;

  @Prop({ unique: true, required: true, index: true })
  username: string;

  @Prop({ index: true })
  canonicalEmail?: string;

  @Prop({ required: true })
  passwordHash: string;
}

export const UserSchema = SchemaFactory.createForClass(User);


UserSchema.index(
  { canonicalEmail: 1 },
  { unique: true, partialFilterExpression: { canonicalEmail: { $type: 'string' } } }
);
