import { Body, Controller, Get, Put, UseGuards } from '@nestjs/common';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import { User } from '../common/decorators/user.decorator';
import { JwtAuthGuard } from '../common/guards/jwt-auth.guard';
import { UsersService } from '../users/users.service';
import { UpdateProfileDto } from './dto/update-profile.dto';
import { ProfileService } from './profile.service';

@ApiTags('profile')
@Controller()
export class ProfileController {
  constructor(
    private readonly svc: ProfileService,
    private readonly users: UsersService,
  ) {}


  private shape(user: any, profile: any) {
    const p = profile ?? {};
    return {
      username: user?.username ?? '',
      displayName: p.displayName ?? null,
      gender: p.gender ?? null,
      birthday: p.birthday ?? null,
      horoscope: p.horoscope ?? null,
      zodiac: p.zodiac ?? null,
      heightCm: p.heightCm ?? null,
      weightKg: p.weightKg ?? null,
      interests: Array.isArray(p.interests) ? p.interests : [],
      avatarUrl: p.avatarUrl ?? null,
    };
  }

  @UseGuards(JwtAuthGuard)
  @ApiBearerAuth()
  @Get('profile')
  async me(@User() u: any) {
    const userId = u?.sub ?? u?.userId ?? u?._id;
    const [user, profile] = await Promise.all([
      this.users.findById(userId),
      this.svc.ensure(userId), 
    ]);
    return this.shape(user, profile);
  }

  @UseGuards(JwtAuthGuard)
  @ApiBearerAuth()
  @Put('profile')
  async update(@User() u: any, @Body() dto: UpdateProfileDto) {
    const userId = u?.sub ?? u?.userId ?? u?._id;


    const { username, ...rest } = dto as any;

    const [user, profile] = await Promise.all([
      this.users.findById(userId),
      this.svc.update(userId, rest),
    ]);

    return this.shape(user, profile);
  }
}
