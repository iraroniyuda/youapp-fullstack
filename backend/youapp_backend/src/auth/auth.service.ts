import { ConflictException, Injectable, UnauthorizedException } from '@nestjs/common';
import { JwtService } from '@nestjs/jwt';
import { InjectModel } from '@nestjs/mongoose';
import * as bcrypt from 'bcryptjs';
import { Model } from 'mongoose';
import { normalizeEmailForUnique } from '../common/utils/email.util';
import { LoginDto } from './dto/login.dto';
import { RegisterDto } from './dto/register.dto';
import { User } from './entities/user.schema';

@Injectable()
export class AuthService {
  constructor(
    @InjectModel(User.name) private users: Model<User>,
    private jwt: JwtService,
  ) {}

  async register(dto: RegisterDto) {
    const emailRaw = dto.email.trim().toLowerCase();
    const username = dto.username.trim().toLowerCase();
    const canonicalEmail = normalizeEmailForUnique(emailRaw);

    // Cek duplikat berdasarkan email, username, atau canonicalEmail (gmail normalisasi)
    const exists = await this.users.findOne({
      $or: [{ email: emailRaw }, { username }, { canonicalEmail }],
    }).lean();

    if (exists) {
      // pakai 409 agar jelas "sudah dipakai"
      throw new ConflictException('Email/username already used');
    }

    const passwordHash = await bcrypt.hash(dto.password, 10);
    await this.users.create({
      email: emailRaw,
      username,
      passwordHash,
      canonicalEmail,
    });

    return { success: true };
  }

  async login(dto: LoginDto) {
    const identifier = dto.identifier.trim();
    let user: User | null = null;

    if (identifier.includes('@')) {
      // login via email → dukung varian bertitik/plus di Gmail
      const raw = identifier.toLowerCase();
      const canonical = normalizeEmailForUnique(raw);
      user = await this.users.findOne({
        $or: [{ email: raw }, { canonicalEmail: canonical }],
      });
    } else {
      // login via username
      user = await this.users.findOne({ username: identifier.toLowerCase() });
    }

    if (!user || !(await bcrypt.compare(dto.password, user.passwordHash))) {
      throw new UnauthorizedException('Invalid credentials');
    }

    const token = await this.jwt.signAsync({
      sub: user._id,
      email: user.email,
      username: user.username,
    });
    return { token };
  }
}
