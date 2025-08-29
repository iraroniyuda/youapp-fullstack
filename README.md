
# YouApp Fullstack Starter (Flutter + NestJS/MongoDB/RabbitMQ)

Monorepo berisi:
- **frontend/**: Flutter app menggunakan GetX sesuai desain (Login/Register/Profile + Edit About + Interests), auto kalkulasi **Horoscope & Chinese Zodiac**.
- **backend/**: NestJS + MongoDB + RabbitMQ + Socket.IO (Auth JWT, Profile CRUD, Chat 1–1 dengan notifikasi via RabbitMQ).

## Prasyarat
- Flutter 3.22+
- Node 18+ / pnpm/npm
- Docker (untuk MongoDB & RabbitMQ via docker-compose)

## Cara Run
### Backend
```bash
cd backend/youapp_backend
cp .env.example .env
docker compose up -d  # jalankan MongoDB & RabbitMQ
pnpm i  # atau npm i
pnpm start:dev  # atau npm run start:dev
# Swagger: http://localhost:3000/api-docs
```

### Frontend
```bash
cd frontend/youapp_flutter
flutter pub get
flutter run --dart-define=YOUAPP_API=http://localhost:3000
```

> Jika mau pakai API publik (techtest.youapp.ai), ganti `YOUAPP_API` ke `http://techtest.youapp.ai`.

## Catatan
- Field Profile mengikuti Figma (Display name, Gender, Birthday, Height, Weight, Horoscope, Zodiac, Interests, Avatar).
- Server otomatis hitung Horoscope & Zodiac saat update profile.
- Tersedia widget tests & unit tests sederhana.
