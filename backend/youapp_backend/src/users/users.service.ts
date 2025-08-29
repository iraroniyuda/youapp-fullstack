import { Injectable, NotFoundException } from '@nestjs/common';
import { InjectModel } from '@nestjs/mongoose';
import { Model, Types } from 'mongoose';
import { Profile } from '../profile/entities/profile.schema';
import { User } from './entities/user.schema';

@Injectable()
export class UsersService {
  constructor(
    @InjectModel(User.name) private readonly userModel: Model<User>,
    @InjectModel(Profile.name) private readonly profileModel: Model<Profile>,
  ) {}

  private ageOf(date?: Date) {
    if (!date) return undefined;
    const now = new Date();
    let age = now.getFullYear() - date.getFullYear();
    const m = now.getMonth() - date.getMonth();
    if (m < 0 || (m === 0 && now.getDate() < date.getDate())) age--;
    return age;
  }

  async findById(id: string) {
    if (!Types.ObjectId.isValid(id)) throw new NotFoundException('User not found');
    const user = await this.userModel.findById(id).lean().exec();
    if (!user) throw new NotFoundException('User not found');
    if ((user as any).passwordHash !== undefined) delete (user as any).passwordHash;
    return user;
  }


  async listFeed({
    page = 1,
    limit = 20,
    excludeUserId,
  }: { page?: number; limit?: number; excludeUserId?: string }) {
    const skip = (page - 1) * limit;

    const match: Record<string, unknown> = {};
    if (excludeUserId && Types.ObjectId.isValid(excludeUserId)) {
      match._id = { $ne: new Types.ObjectId(excludeUserId) };
    }

    const pipeline: any[] = [
      Object.keys(match).length ? { $match: match } : null,

      {
        $lookup: {
          from: 'profiles',
          let: { uid: '$_id' },
          pipeline: [
            {
              $match: {
                $expr: {
                  $or: [
                    { $eq: ['$userId', '$$uid'] },
                    { $eq: ['$userId', { $toString: '$$uid' }] },
                  ],
                },
              },
            },
            {
              $project: {
                _id: 0,
                displayName: 1,
                birthday: 1,
                horoscope: 1,
                zodiac: 1,
                avatarUrl: 1,
                updatedAt: 1,
              },
            },
          ],
          as: 'profile',
        },
      },
      { $unwind: { path: '$profile', preserveNullAndEmptyArrays: true } },

      {
        $project: {
          _id: 1,
          username: 1,
          displayName: '$profile.displayName',
          birthday: '$profile.birthday',
          horoscope: '$profile.horoscope',
          zodiac: '$profile.zodiac',
          avatarUrl: '$profile.avatarUrl',
          updatedAt: '$profile.updatedAt',
        },
      },
      { $sort: { updatedAt: -1, _id: -1 } },
      { $skip: skip },
      { $limit: limit },
    ].filter(Boolean);

    const [rows, total] = await Promise.all([
      this.userModel.aggregate(pipeline).allowDiskUse(true).exec(),
      this.userModel.countDocuments(match).exec(),
    ]);

    const data = rows.map((it: any) => ({
      id: it._id,
      username: it.username,
      displayName: it.displayName ?? it.username,
      avatarUrl: it.avatarUrl ?? null,
      horoscope: it.horoscope ?? null,
      zodiac: it.zodiac ?? null,
      birthday: it.birthday ?? null,
    }));

    return { data, page, limit, total };
  }

}
