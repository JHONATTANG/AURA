import { ForbiddenException, Injectable, NotFoundException } from '@nestjs/common';
import { PrismaService } from '../common/prisma.service';

@Injectable()
export class TelemetryService {
  constructor(private prisma: PrismaService) {}

  private async assertOwner(userId: string, deviceId: string) {
    const d = await this.prisma.device.findUnique({ where: { id: deviceId } });
    if (!d) throw new NotFoundException({ code: 'NOT_FOUND', message: 'Dispositivo no encontrado.' });
    if (d.ownerId !== userId) {
      throw new ForbiddenException({ code: 'FORBIDDEN', message: 'Sin acceso.' });
    }
  }

  async history(userId: string, deviceId: string, from: string, to: string) {
    await this.assertOwner(userId, deviceId);
    return this.prisma.telemetry.findMany({
      where: {
        deviceId,
        time: { gte: new Date(from), lte: new Date(to) },
      },
      orderBy: { time: 'asc' },
    });
  }

  async events(userId: string, deviceId: string) {
    await this.assertOwner(userId, deviceId);
    const rows = await this.prisma.event.findMany({
      where: { deviceId },
      orderBy: { time: 'desc' },
      take: 200,
    });
    return rows.map((e) => ({ ...e, id: Number(e.id) }));
  }
}
