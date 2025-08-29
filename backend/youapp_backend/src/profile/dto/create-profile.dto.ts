
import { IsOptional, IsString, IsInt, Min, Max } from 'class-validator';
export class CreateProfileDto {
  @IsOptional() @IsString() displayName?: string;
  @IsOptional() @IsString() gender?: string;
  @IsOptional() @IsString() birthday?: string;
  @IsOptional() @IsInt() @Min(50) @Max(250) heightCm?: number;
  @IsOptional() @IsInt() @Min(20) @Max(300) weightKg?: number;
  @IsOptional() interests?: string[];
  @IsOptional() avatarUrl?: string;
}
