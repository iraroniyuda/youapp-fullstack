import { Module } from '@nestjs/common';
import { JwtModule } from '@nestjs/jwt';
import { MongooseModule } from '@nestjs/mongoose';
import { PassportModule } from '@nestjs/passport';

import { AuthController } from './auth.controller';
import { AuthService } from './auth.service';
import { JwtStrategy } from './jwt.strategy';

import { User, UserSchema } from './entities/user.schema';

@Module({
  imports: [
    // Passport untuk guard berbasis strategy
    PassportModule.register({ defaultStrategy: 'jwt', session: false }),

    // JWT untuk sign/verify token
    JwtModule.register({
      global: true,
      secret: process.env.JWT_SECRET || 'dev_secret',           
      signOptions: { expiresIn: process.env.JWT_EXPIRES_IN || '7d' },
    }),

    // Model user (untuk login, dll.)
    MongooseModule.forFeature([{ name: User.name, schema: UserSchema }]),
  ],
  controllers: [AuthController],
  providers: [
    AuthService,
    JwtStrategy,  // strategy yang dipakai JwtAuthGuard('jwt')
  ],
  // diexport agar bisa dipakai modul lain (UsersModule, ProfileModule, dsb.)
  exports: [
    AuthService,
    JwtModule,
    PassportModule,
    MongooseModule,
  ],
})
export class AuthModule {}
