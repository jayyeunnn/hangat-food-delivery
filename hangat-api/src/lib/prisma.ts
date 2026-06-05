import { PrismaClient } from '@prisma/client';
import { isProd } from '../config/env.js';

/**
 * Prisma client singleton — cegah pembuatan koneksi berlebih saat
 * hot-reload di development (tsx watch).
 */
const globalForPrisma = globalThis as unknown as { prisma?: PrismaClient };

export const prisma =
  globalForPrisma.prisma ??
  new PrismaClient({
    log: isProd ? ['error'] : ['query', 'warn', 'error'],
  });

if (!isProd) globalForPrisma.prisma = prisma;
