// src/auth/jwt.strategy.ts
import { Injectable } from '@nestjs/common';
import { PassportStrategy } from '@nestjs/passport';
import { ExtractJwt, Strategy } from 'passport-jwt';

type JwtPayload = { sub: string; email?: string; username?: string };

@Injectable()
export class JwtStrategy extends PassportStrategy(Strategy) {
  constructor() {
    super({
      jwtFromRequest: ExtractJwt.fromAuthHeaderAsBearerToken(),
      ignoreExpiration: false,
      secretOrKey: process.env.JWT_SECRET || 'dev_secret',
    });
  }

  // Data yang dikembalikan di sini akan tersedia di req.user
  async validate(payload: JwtPayload) {
    // kembalikan sub & userId (duplikat) agar kompatibel
    return {
      sub: payload.sub,
      userId: payload.sub,
      email: payload.email,
      username: payload.username,
    };
  }
}
