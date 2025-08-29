import { BadRequestException, Body, Controller, Post } from '@nestjs/common';
import { ApiOperation, ApiTags } from '@nestjs/swagger';
import { AuthService } from './auth.service';
import { RegisterDto } from './dto/register.dto';

@ApiTags('auth')
@Controller() 
export class AuthController {
  constructor(private readonly svc: AuthService) {}

  @ApiOperation({ summary: 'Register a new user' })
  @Post('register') // -> /api/register
  register(@Body() dto: RegisterDto) {
    return this.svc.register(dto);
  }

  @ApiOperation({ summary: 'Login with email/username + password' })
  @Post('login') // -> /api/login
  login(@Body() b: any) {
    const pick = (v: unknown) =>
      typeof v === 'string' && v.trim().length > 0 ? v.trim() : undefined;

    const identifier =
      pick(b?.identifier) ?? pick(b?.email) ?? pick(b?.username);
    const password = pick(b?.password);

    if (!identifier || !password) {
      throw new BadRequestException('identifier and password are required');
    }

    return this.svc.login({ identifier, password });
  }
}
