import 'reflect-metadata'; // <-- penting untuk @Type(() => Number)
import { validateDto } from '../../../test/utils/validate-dto';
import { ViewMessagesQuery } from './view-messages.query';

describe('ViewMessagesQuery', () => {
  it('all optional fields omitted -> ok', async () => {
    const errs = await validateDto(ViewMessagesQuery, {});
    expect(errs).toHaveLength(0);
  });

  it('accepts peerId & conversationId as strings', async () => {
    const errs = await validateDto(ViewMessagesQuery, {
      peerId: '507f191e810c19729de860ea',
      conversationId: '507f1f77bcf86cd799439011',
    });
    expect(errs).toHaveLength(0);
  });

  it('rejects non-string peerId/conversationId', async () => {
    const errs = await validateDto(ViewMessagesQuery, {
      peerId: { a: 1 } as any,
      conversationId: 999 as any,
    });
    const s = JSON.stringify(errs);
    expect(s).toMatch(/peerId/i);
    expect(s).toMatch(/conversationId/i);
  });

  it('accepts page/limit as number strings (akan di-transform)', async () => {
    const errs = await validateDto(ViewMessagesQuery, { page: '2', limit: '50' } as any);
    expect(errs).toHaveLength(0);
  });

  it('rejects page/limit when not number strings', async () => {
    const errs = await validateDto(ViewMessagesQuery, { page: 'x', limit: '1.5' } as any);
    const s = JSON.stringify(errs);
    expect(s).toMatch(/page/i);
    expect(s).toMatch(/limit/i);
  });
});
