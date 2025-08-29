import { registerDecorator, ValidationArguments, ValidationOptions } from 'class-validator';
import { hasGmailDotOrPlus, isGmailAddress } from '../utils/email.util';

export function NoGmailDotsOrPlus(options?: ValidationOptions) {
  return function (object: any, propertyName: string) {
    registerDecorator({
      name: 'noGmailDotsOrPlus',
      target: object.constructor,
      propertyName,
      options,
      validator: {
        validate(value: any) {
          if (typeof value !== 'string') return false;
          if (!isGmailAddress(value)) return true;
          return !hasGmailDotOrPlus(value);
        },
        defaultMessage(_: ValidationArguments) {
          return 'Untuk alamat Gmail, tidak boleh memakai titik atau tag (+) sebelum "@".';
        },
      },
    });
  };
}
