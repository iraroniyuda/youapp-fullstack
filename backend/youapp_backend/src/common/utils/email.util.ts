export function normalizeEmailForUnique(raw: string): string {
  const s = (raw || '').trim().toLowerCase();
  const at = s.lastIndexOf('@');
  if (at <= 0) return s;
  let local = s.slice(0, at);
  let domain = s.slice(at + 1);

  if (domain === 'googlemail.com') domain = 'gmail.com';

  if (domain === 'gmail.com') {
    local = local.split('+')[0];
    local = local.replace(/\./g, '');
  }
  return `${local}@${domain}`;
}

export function isGmailAddress(raw: string): boolean {
  const d = (raw || '').split('@')[1]?.toLowerCase();
  return d === 'gmail.com' || d === 'googlemail.com';
}

export function hasGmailDotOrPlus(raw: string): boolean {
  const at = (raw || '').indexOf('@');
  if (at < 0) return false;
  const local = raw.slice(0, at);
  return local.includes('.') || local.includes('+');
}
