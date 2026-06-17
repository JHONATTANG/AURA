import {
  Body,
  Controller,
  Delete,
  Get,
  Param,
  Patch,
  Post,
  Put,
  Req,
  UseGuards,
} from '@nestjs/common';
import { JwtGuard } from '../auth/jwt.guard';
import { DevicesService } from './devices.service';

@Controller('devices')
@UseGuards(JwtGuard)
export class DevicesController {
  constructor(private devices: DevicesService) {}

  @Get()
  list(@Req() req: any) {
    return this.devices.list(req.userId);
  }

  @Post('claim')
  claim(@Req() req: any, @Body() body: { serial: string; claim_secret: string }) {
    return this.devices.claim(req.userId, body.serial, body.claim_secret);
  }

  @Get(':id')
  get(@Req() req: any, @Param('id') id: string) {
    return this.devices.get(req.userId, id);
  }

  @Patch(':id')
  rename(@Req() req: any, @Param('id') id: string, @Body() body: { name: string }) {
    return this.devices.rename(req.userId, id, body.name);
  }

  @Delete(':id')
  unbind(@Req() req: any, @Param('id') id: string) {
    return this.devices.unbind(req.userId, id);
  }

  @Get(':id/config')
  getConfig(@Req() req: any, @Param('id') id: string) {
    return this.devices.getConfig(req.userId, id);
  }

  @Put(':id/config')
  saveConfig(@Req() req: any, @Param('id') id: string, @Body() body: { config: any }) {
    return this.devices.saveConfig(req.userId, id, body.config);
  }
}
