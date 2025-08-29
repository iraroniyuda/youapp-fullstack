// src/chat/dto/view-messages.query.ts
import { Type } from 'class-transformer';
import { IsInt, IsOptional, IsString, Min } from 'class-validator';

export class ViewMessagesQuery {
  @IsOptional() @IsString()
  peerId?: string;

  @IsOptional() @IsString()
  conversationId?: string;

  @IsOptional() @Type(() => Number) @IsInt() @Min(1)
  page?: number;

  @IsOptional() @Type(() => Number) @IsInt() @Min(1)
  limit?: number;
}
