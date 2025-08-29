import {
  BadRequestException,
  Body,
  Controller,
  Get,
  HttpCode,
  Post,
  Query,
  Req,
  UseGuards,
} from '@nestjs/common';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import { Request } from 'express';
import { JwtAuthGuard } from '../auth/jwt-auth.guard';
import { ChatService } from './chat.service';
import { SendMessageDto } from './dto/send-message.dto';
import { ViewMessagesQuery } from './dto/view-messages.query';

@ApiTags('chat')
@ApiBearerAuth()
@UseGuards(JwtAuthGuard)
@Controller() 
export class ChatController {
  constructor(private readonly svc: ChatService) {}

  @Get('conversations')
  conversations(@Req() req: Request) {
    const me = (req as any).user?.userId;
    if (!me) throw new BadRequestException('Invalid auth user');
    return this.svc.listConversations(me);
  }

  @Get('viewMessages')
  viewMessages(@Req() req: Request, @Query() q: ViewMessagesQuery) {
    const me = (req as any).user?.userId;
    if (!me) throw new BadRequestException('Invalid auth user');
    return this.svc.viewMessages(me, {
      peerId: q.peerId,
      conversationId: q.conversationId,
      page: q.page,
      limit: q.limit,
    });
  }

  @Post('sendMessage')
  sendMessage(@Req() req: Request, @Body() dto: SendMessageDto) {
    const me = (req as any).user?.userId;
    if (!me) throw new BadRequestException('Invalid auth user');
    return this.svc.sendMessage(me, dto.toUserId, dto.body);
  }

  @Post('markRead')
  @HttpCode(200) 
  markRead(@Req() req: Request, @Body() dto: { conversationId: string }) {
    const me = (req as any).user?.userId;
    if (!me) throw new BadRequestException('Invalid auth user');
    return this.svc.markRead(me, dto.conversationId);
  }

  @Get('unreadCount')
  unreadCount(@Req() req: Request) {
    const me = (req as any).user?.userId;
    if (!me) throw new BadRequestException('Invalid auth user');
    return this.svc.unreadCount(me);
  }
}
