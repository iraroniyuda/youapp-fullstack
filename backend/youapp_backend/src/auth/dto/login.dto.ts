// src/auth/dto/login.dto.ts
import { Transform } from 'class-transformer';
import { IsString, MinLength } from 'class-validator';

export class LoginDto {
  @Transform(({ obj }) => {
    const pick = (v: unknown) =>
      typeof v === 'string' && v.trim() !== '' ? v.trim() : undefined;
    return pick(obj?.identifier) ?? pick(obj?.email) ?? pick(obj?.username);
  })
  @IsString()
  @MinLength(1)
  identifier!: string;

  @Transform(({ value }) => (typeof value === 'string' ? value.trim() : value))
  @IsString()
  @MinLength(1)
  password!: string;
}
