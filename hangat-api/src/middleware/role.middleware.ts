import type { NextFunction, Request, Response } from 'express';
import type { Role } from '@prisma/client';
import { AppError } from './error.middleware.js';

/**
 * requireRole — batasi akses ke role tertentu.
 * Harus dipanggil setelah authenticate (butuh req.user).
 *
 * Contoh: router.use(authenticate, requireRole('RESTAURANT'))
 */
export const requireRole =
  (...roles: Role[]) =>
  (req: Request, _res: Response, next: NextFunction) => {
    if (!req.user) {
      throw new AppError(403, 'Profil belum lengkap. Selesaikan registrasi terlebih dahulu.');
    }
    if (!roles.includes(req.user.role)) {
      throw new AppError(403, `Akses ditolak. Butuh role: ${roles.join(' / ')}.`);
    }
    next();
  };
