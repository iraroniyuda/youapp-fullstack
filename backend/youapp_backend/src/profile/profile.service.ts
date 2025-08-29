// src/profile/profile.service.ts
import { Injectable } from '@nestjs/common';
import { InjectModel } from '@nestjs/mongoose';
import { Model } from 'mongoose';
import { chineseZodiac, westernZodiac } from '../common/zodiac.util';
import { UpdateProfileDto } from './dto/update-profile.dto';
import { Profile } from './entities/profile.schema';

@Injectable()
export class ProfileService {
  constructor(@InjectModel(Profile.name) private readonly profiles: Model<Profile>) {}

  async get(userId: string) {
    return this.profiles.findOne({ userId }).lean();
  }

  async ensure(userId: string) {
    const existing = await this.get(userId);
    if (existing) return existing;

    await this.profiles.updateOne(
      { userId },
      { $setOnInsert: { userId, interests: [] } },
      { upsert: true },
    );
    return this.get(userId);
  }

  async update(userId: string, dto: UpdateProfileDto) {
    const set: any = {};
    if (dto.displayName !== undefined) set.displayName = dto.displayName;
    if (dto.gender !== undefined) set.gender = dto.gender;

    if (dto.height !== undefined) set.heightCm = Number(dto.height);
    if (dto.heightCm !== undefined) set.heightCm = Number(dto.heightCm);

    if (dto.weight !== undefined) set.weightKg = Number(dto.weight);
    if (dto.weightKg !== undefined) set.weightKg = Number(dto.weightKg);

    if (dto.avatar !== undefined) set.avatarUrl = dto.avatar;
    if (dto.avatarUrl !== undefined) set.avatarUrl = dto.avatarUrl;

    if (dto.interests !== undefined) set.interests = dto.interests;

    if (dto.birthday) {
      const d = new Date(dto.birthday);
      if (!isNaN(+d)) {
        set.birthday = d;
        set.horoscope = westernZodiac(d);
        set.zodiac = chineseZodiac(d);
      }
    }

    const updateDoc: any = { $set: set, $setOnInsert: { userId } };
    if (set.interests === undefined) {
      updateDoc.$setOnInsert.interests = [];
    }

    await this.profiles.updateOne({ userId }, updateDoc, { upsert: true });
    return this.profiles.findOne({ userId }).lean();
  }
}