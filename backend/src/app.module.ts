import { Module } from '@nestjs/common';
import { ConfigModule } from '@nestjs/config';
import { ThrottlerModule } from '@nestjs/throttler';
import { PrismaModule } from './common/prisma.module';
import { AuthModule } from './auth/auth.module';
import { DevicesModule } from './devices/devices.module';
import { TelemetryModule } from './telemetry/telemetry.module';
import { HealthController } from './health.controller';

// Módulos del backend AURA (MCD §12.1). Los módulos realtime/ingest/alerts/events
// se añaden siguiendo el mismo patrón (ver README "Backend").
@Module({
  imports: [
    ConfigModule.forRoot({ isGlobal: true }),
    ThrottlerModule.forRoot([{ ttl: 60000, limit: 120 }]),
    PrismaModule,
    AuthModule,
    DevicesModule,
    TelemetryModule,
  ],
  controllers: [HealthController],
})
export class AppModule {}
