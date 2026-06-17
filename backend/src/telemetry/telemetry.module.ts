import { Module } from '@nestjs/common';
import { JwtModule } from '@nestjs/jwt';
import { TelemetryController } from './telemetry.controller';
import { TelemetryService } from './telemetry.service';
import { JwtGuard } from '../auth/jwt.guard';

@Module({
  imports: [JwtModule.register({})],
  controllers: [TelemetryController],
  providers: [TelemetryService, JwtGuard],
})
export class TelemetryModule {}
