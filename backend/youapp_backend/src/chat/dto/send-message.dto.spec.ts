import { validateDto } from '../../../test/utils/validate-dto';
import { SendMessageDto } from './send-message.dto';

describe('SendMessageDto', () => {
  it('valid payload passes', async () => {
    const errs = await validateDto(SendMessageDto, {
      toUserId: '507f191e810c19729de860ea',
      body: 'hello there',
    });
    expect(errs).toHaveLength(0);
  });

  it('rejects empty toUserId', async () => {
    const errs = await validateDto(SendMessageDto, {
      toUserId: '',
      body: 'x',
    } as any);
    expect(JSON.stringify(errs)).toMatch(/toUserId/i);
  });

  it('rejects empty body', async () => {
    const errs = await validateDto(SendMessageDto, {
      toUserId: '507f191e810c19729de860ea',
      body: '',
    });
    expect(JSON.stringify(errs)).toMatch(/body/i);
  });

  it('rejects non-string types', async () => {
    const errs = await validateDto(SendMessageDto, {
      toUserId: 123 as any,
      body: { a: 1 } as any,
    });
    const s = JSON.stringify(errs);
    expect(s).toMatch(/toUserId/i);
    expect(s).toMatch(/body/i);
  });
});
