import { Module } from '@nestjs/common';
import { JwtModule } from '@nestjs/jwt';
import { DevicesController } from './devices.controller';
import { DevicesService } from './devices.service';
import { JwtGuard } from '../auth/jwt.guard';

@Module({
  imports: [JwtModule.register({})],
  controllers: [DevicesController],
  providers: [DevicesService, JwtGuard],
})
export class DevicesModule {}
