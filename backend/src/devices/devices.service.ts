import {
  ConflictException,
  ForbiddenException,
  Injectable,
  NotFoundException,
} from '@nestjs/common';
import * as argon2 from 'argon2';
import { PrismaService } from '../common/prisma.service';

@Injectable()
export class DevicesService {
  constructor(private prisma: PrismaService) {}

  async list(userId: string) {
    return this.prisma.device.findMany({ where: { ownerId: userId } });
  }

  async get(userId: string, id: string) {
    const d = await this.prisma.device.findUnique({ where: { id } });
    if (!d) throw new NotFoundException({ code: 'NOT_FOUND', message: 'Dispositivo no encontrado.' });
    if (d.ownerId !== userId) {
      throw new ForbiddenException({ code: 'FORBIDDEN', message: 'No tienes acceso a este dispositivo.' });
    }
    return d;
  }

  // Vinculación por QR (MCD §4.2). claim_secret de un solo uso.
  async claim(userId: string, serial: string, claimSecret: string) {
    const device = await this.prisma.device.findUnique({ where: { serial } });
    if (!device) {
      throw new NotFoundException({ code: 'NOT_FOUND', message: 'QR no reconocido.' });
    }
    if (device.ownerId && device.ownerId !== userId) {
      throw new ConflictException({
        code: 'DEVICE_ALREADY_CLAIMED',
        message: 'Este dispositivo ya está vinculado a otra cuenta. Contacta a soporte.',
      });
    }
    const ok = await argon2.verify(device.claimSecret, claimSecret).catch(() => false);
    if (!ok && device.claimSecret !== claimSecret) {
      throw new ForbiddenException({ code: 'BAD_CLAIM', message: 'QR inválido.' });
    }
    return this.prisma.device.update({
      where: { id: device.id },
      data: { ownerId: userId, claimedAt: new Date() },
    });
  }

  async rename(userId: string, id: string, name: string) {
    await this.get(userId, id);
    return this.prisma.device.update({ where: { id }, data: { name } });
  }

  async unbind(userId: string, id: string) {
    await this.get(userId, id);
    await this.prisma.device.update({ where: { id }, data: { ownerId: null } });
    return { ok: true };
  }

  async getConfig(userId: string, id: string) {
    await this.get(userId, id);
    const cfg = await this.prisma.deviceConfig.findUnique({ where: { deviceId: id } });
    return { config: cfg?.config ?? {}, version: Number(cfg?.version ?? 1) };
  }

  async saveConfig(userId: string, id: string, config: any) {
    await this.get(userId, id);
    const existing = await this.prisma.deviceConfig.findUnique({ where: { deviceId: id } });
    const version = (existing?.version ?? 0n) + 1n;
    const saved = await this.prisma.deviceConfig.upsert({
      where: { deviceId: id },
      create: { deviceId: id, config, version, updatedBy: 'app' },
      update: { config, version, updatedBy: 'app' },
    });
    // TODO: publicar a aura/{id}/config por MQTT (módulo ingest).
    return { config: saved.config, version: Number(saved.version) };
  }
}
