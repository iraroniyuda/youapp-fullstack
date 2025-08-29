import { plainToInstance } from 'class-transformer';
import { validate } from 'class-validator';

export async function validateDto<T>(Cls: new () => T, payload: any) {
  const dto = plainToInstance(Cls, payload);
  return validate(dto as object, { whitelist: true });
}
