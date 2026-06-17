import { Controller, Get, Param, Query, Req, UseGuards } from '@nestjs/common';
import { JwtGuard } from '../auth/jwt.guard';
import { TelemetryService } from './telemetry.service';

@Controller('devices/:id')
@UseGuards(JwtGuard)
export class TelemetryController {
  constructor(private telemetry: TelemetryService) {}

  @Get('telemetry')
  history(
    @Req() req: any,
    @Param('id') id: string,
    @Query('from') from: string,
    @Query('to') to: string,
  ) {
    return this.telemetry.history(req.userId, id, from, to);
  }

  @Get('events')
  events(@Req() req: any, @Param('id') id: string) {
    return this.telemetry.events(req.userId, id);
  }
}
