
String westernZodiac(DateTime d) {
  final m = d.month, day = d.day;
  if ((m==3 && day>=21) || (m==4 && day<=19)) return 'Aries';
  if ((m==4 && day>=20) || (m==5 && day<=20)) return 'Taurus';
  if ((m==5 && day>=21) || (m==6 && day<=21)) return 'Gemini';
  if ((m==6 && day>=22) || (m==7 && day<=22)) return 'Cancer';
  if ((m==7 && day>=23) || (m==8 && day<=22)) return 'Leo';
  if ((m==8 && day>=23) || (m==9 && day<=22)) return 'Virgo';
  if ((m==9 && day>=23) || (m==10 && day<=23)) return 'Libra';
  if ((m==10 && day>=24) || (m==11 && day<=21)) return 'Scorpio';
  if ((m==11 && day>=22) || (m==12 && day<=21)) return 'Sagittarius';
  if ((m==12 && day>=22) || (m==1 && day<=19)) return 'Capricorn';
  if ((m==1 && day>=20) || (m==2 && day<=18)) return 'Aquarius';
  return 'Pisces';
}

String chineseZodiac(DateTime d) {
  const animals = [
    'Rat','Ox','Tiger','Rabbit','Dragon','Snake',
    'Horse','Goat','Monkey','Rooster','Dog','Pig'
  ];
  final idx = (d.year - 1900) % 12;
  return animals[idx < 0 ? idx + 12 : idx];
}
