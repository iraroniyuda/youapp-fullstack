import { validateDto } from '../../../test/utils/validate-dto';
import { MarkReadDto } from './mark-read.dto';

describe('MarkReadDto', () => {
  it('valid payload passes', async () => {
    const errs = await validateDto(MarkReadDto, {
      conversationId: '507f191e810c19729de860ea',
    });
    expect(errs).toHaveLength(0);
  });

  it('rejects empty conversationId', async () => {
    const errs = await validateDto(MarkReadDto, {
      conversationId: '',
    } as any);
    expect(JSON.stringify(errs)).toMatch(/conversationId/i);
  });

  it('rejects non-string conversationId', async () => {
    const errs = await validateDto(MarkReadDto, {
      conversationId: 123 as any,
    });
    expect(JSON.stringify(errs)).toMatch(/conversationId/i);
  });
});
