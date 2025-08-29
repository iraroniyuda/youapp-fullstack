import { BadRequestException } from '@nestjs/common';
import { Test } from '@nestjs/testing';
import { ChatController } from './chat.controller';
import { ChatService } from './chat.service';

const mockSvc = {
  listConversations: jest.fn(),
  viewMessages: jest.fn(),
  sendMessage: jest.fn(),
  markRead: jest.fn(),
  unreadCount: jest.fn(),
};

function mockReq(userId?: string) {
  return { user: userId ? { userId } : undefined } as any;
}

describe('ChatController', () => {
  let ctrl: ChatController;

  beforeEach(async () => {
    const mod = await Test.createTestingModule({
      controllers: [ChatController],
      providers: [{ provide: ChatService, useValue: mockSvc }],
    }).compile();

    ctrl = mod.get(ChatController);
    jest.clearAllMocks();
  });

  it('conversations: throws when no user', () => {
    // throw terjadi sinkron, jadi pakai toThrow (bukan rejects)
    expect(() => ctrl.conversations(mockReq(undefined)))
      .toThrow(BadRequestException);
  });

  it('conversations: calls service with userId', async () => {
    mockSvc.listConversations.mockResolvedValueOnce(['ok']);
    const res = await ctrl.conversations(mockReq('u1'));
    expect(mockSvc.listConversations).toHaveBeenCalledWith('u1');
    expect(res).toEqual(['ok']);
  });

  it('viewMessages: tanpa pipeline Nest, query tetap string', async () => {
    mockSvc.viewMessages.mockResolvedValueOnce({ data: [] });
    await ctrl.viewMessages(
      mockReq('me'),
      { peerId: 'p', page: '1', limit: '30' } as any
    );
    // Expect string, karena unit test memanggil method langsung (tidak lewat ValidationPipe transform)
    expect(mockSvc.viewMessages).toHaveBeenCalledWith('me', {
      peerId: 'p',
      conversationId: undefined,
      page: '1',
      limit: '30',
    });
  });

  it('sendMessage: forwards dto', async () => {
    mockSvc.sendMessage.mockResolvedValueOnce({ id: 'm1' });
    const res = await ctrl.sendMessage(mockReq('me'), { toUserId: 'u2', body: 'hi' });
    expect(mockSvc.sendMessage).toHaveBeenCalledWith('me', 'u2', 'hi');
    expect(res).toEqual({ id: 'm1' });
  });

  it('markRead: forwards dto', async () => {
    mockSvc.markRead.mockResolvedValueOnce({ updated: 1 });
    const res = await ctrl.markRead(mockReq('me'), { conversationId: 'c1' });
    expect(mockSvc.markRead).toHaveBeenCalledWith('me', 'c1');
    expect(res).toEqual({ updated: 1 });
  });

  it('unreadCount: forwards call', async () => {
    mockSvc.unreadCount.mockResolvedValueOnce({ unread: 5, threads: 2 });
    const res = await ctrl.unreadCount(mockReq('me'));
    expect(mockSvc.unreadCount).toHaveBeenCalledWith('me');
    expect(res).toEqual({ unread: 5, threads: 2 });
  });
});
