// src/profile/entities/profile.schema.ts
import { Prop, Schema, SchemaFactory } from '@nestjs/mongoose';
import { HydratedDocument } from 'mongoose';

export type ProfileDocument = HydratedDocument<Profile>; 

@Schema({ timestamps: true })
export class Profile {
  @Prop({ required: true, index: true, unique: true })
  userId: string;

  @Prop() displayName?: string;
  @Prop() gender?: string;

  @Prop() birthday?: Date;
  @Prop() horoscope?: string;
  @Prop() zodiac?: string;

  @Prop() heightCm?: number;
  @Prop() weightKg?: number;

  @Prop({ type: [String], default: [] })
  interests?: string[];

  @Prop() avatarUrl?: string;
}

export const ProfileSchema = SchemaFactory.createForClass(Profile);
