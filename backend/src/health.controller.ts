import { Controller, Get } from '@nestjs/common';

@Controller()
export class HealthController {
  @Get('health')
  health() {
    return { status: 'ok', service: 'aura-backend', version: '1.1.0' };
  }

  @Get('app/version')
  appVersion() {
    // MCD §11 — gate de actualización de la app móvil.
    return { minSupported: '1.0.0', latest: '1.1.0', url: '' };
  }
}
