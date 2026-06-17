import { PrismaClient } from '@prisma/client';
import * as argon2 from 'argon2';

// Seed de demostración para el entorno DEV (MCD §3.2).
const prisma = new PrismaClient();

async function main() {
  const user = await prisma.user.upsert({
    where: { email: 'demo@aura.app' },
    update: {},
    create: {
      email: 'demo@aura.app',
      fullName: 'Usuario Demo',
      emailVerified: true,
      passwordHash: await argon2.hash('demo1234'),
    },
  });

  await prisma.device.upsert({
    where: { serial: 'AURA-A01-2026-0001' },
    update: {},
    create: {
      serial: 'AURA-A01-2026-0001',
      claimSecret: 'demo',
      apiKeyHash: await argon2.hash('device-api-key-demo'),
      ownerId: user.id,
      name: 'Jardín Norte',
      online: true,
      claimedAt: new Date(),
    },
  });

  console.log('Seed completado: demo@aura.app / demo1234');
}

main().finally(() => prisma.$disconnect());
