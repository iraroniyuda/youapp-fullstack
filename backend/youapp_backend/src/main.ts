// src/main.ts
import { ValidationPipe } from '@nestjs/common';
import { NestFactory } from '@nestjs/core';
import { DocumentBuilder, SwaggerModule } from '@nestjs/swagger';
import { json, urlencoded } from 'express';
import { AppModule } from './app.module';

async function bootstrap() {
  const app = await NestFactory.create(AppModule);

  app.setGlobalPrefix('api');

  app.use(json({ limit: '10mb' }));
  app.use(urlencoded({ limit: '10mb', extended: true }));

  const originsEnv = process.env.CORS_ORIGINS?.trim();
  const origin =
    !originsEnv || originsEnv === '*'
      ? true
      : originsEnv.split(',').map((s) => s.trim()).filter(Boolean);

  app.enableCors({
    origin,
    credentials: true,
    methods: ['GET', 'POST', 'PUT', 'PATCH', 'DELETE', 'OPTIONS', 'HEAD'],
    allowedHeaders: ['Authorization', 'Content-Type'],
  });


  app.useGlobalPipes(new ValidationPipe({
    whitelist: true,
    transform: true,
    transformOptions: { enableImplicitConversion: true },
  }));


  const config = new DocumentBuilder()
    .setTitle('YouApp API')
    .setDescription('Backend for login, profile, and chat')
    .setVersion('1.0')
    .addBearerAuth()
    .build();
  const document = SwaggerModule.createDocument(app, config);
  SwaggerModule.setup('api/docs', app, document);

  const port = Number(process.env.PORT ?? 3000);
  const host = process.env.HOST ?? '0.0.0.0';
  await app.listen(port, host);

  const prettyHost = host === '0.0.0.0' ? 'localhost' : host;
  console.log(`API running at http://${prettyHost}:${port}/api`);
  console.log(`Swagger at     http://${prettyHost}:${port}/api/docs`);
}
bootstrap();
