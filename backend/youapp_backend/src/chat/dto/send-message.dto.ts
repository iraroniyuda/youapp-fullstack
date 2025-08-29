// src/chat/dto/send-message.dto.ts
import { ApiProperty } from '@nestjs/swagger';
import { IsNotEmpty, IsString } from 'class-validator';

export class SendMessageDto {
  @ApiProperty() @IsString() @IsNotEmpty() toUserId: string;
  @ApiProperty() @IsString() @IsNotEmpty() body: string;
}

// src/chat/dto/view-messages.query.ts
import { ApiPropertyOptional } from '@nestjs/swagger';
import { IsNumberString, IsOptional } from 'class-validator';

export class ViewMessagesQuery {
  @ApiPropertyOptional({ description: 'peer userId (alternatif conversationId)' })
  @IsOptional() @IsString() peerId?: string;

  @ApiPropertyOptional() @IsOptional() @IsString() conversationId?: string;

  @ApiPropertyOptional() @IsOptional() @IsNumberString() page?: string;
  @ApiPropertyOptional() @IsOptional() @IsNumberString() limit?: string;
}
