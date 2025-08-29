import { ApiPropertyOptional } from '@nestjs/swagger';
import { Type } from 'class-transformer';
import { IsArray, IsDateString, IsInt, IsOptional, IsString } from 'class-validator';

export class UpdateProfileDto {
  @ApiPropertyOptional() @IsOptional() @IsString() displayName?: string;
  @ApiPropertyOptional() @IsOptional() @IsString() gender?: string;

  @ApiPropertyOptional({ description: 'YYYY-MM-DD' })
  @IsOptional() @IsDateString() birthday?: string;

  @ApiPropertyOptional() @IsOptional() @IsString() horoscope?: string;
  @ApiPropertyOptional() @IsOptional() @IsString() zodiac?: string;

  @ApiPropertyOptional() @IsOptional() @Type(() => Number) @IsInt() height?: number;
  @ApiPropertyOptional() @IsOptional() @Type(() => Number) @IsInt() heightCm?: number;

  @ApiPropertyOptional() @IsOptional() @Type(() => Number) @IsInt() weight?: number;
  @ApiPropertyOptional() @IsOptional() @Type(() => Number) @IsInt() weightKg?: number;

  @ApiPropertyOptional({ type: [String] })
  @IsOptional() @IsArray() interests?: string[];

  @ApiPropertyOptional() @IsOptional() @IsString() avatar?: string;
  @ApiPropertyOptional() @IsOptional() @IsString() avatarUrl?: string;
}
