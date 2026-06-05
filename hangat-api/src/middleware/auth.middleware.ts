import type { NextFunction, Request, Response } from 'express';
import { getFirebaseAuth } from '../lib/firebase-admin.js';
import { prisma } from '../lib/prisma.js';
import { AppError } from './error.middleware.js';
import { asyncHandler } from '../utils/asyncHandler.js';

/**
 * authenticate — verifikasi Firebase ID token dari header
 *   Authorization: Bearer <idToken>
 * Setelah lolos: req.firebaseUser terisi, dan req.user = record DB
 * (null bila user belum register).
 */
export const authenticate = asyncHandler(
  async (req: Request, _res: Response, next: NextFunction) => {
    const header = req.headers.authorization;
    if (!header?.startsWith('Bearer ')) {
      throw new AppError(401, 'Token tidak ditemukan. Sertakan header Authorization: Bearer <token>.');
    }

    const token = header.slice(7).trim();
    if (!token) throw new AppError(401, 'Token kosong.');

    let decoded;
    try {
      decoded = await getFirebaseAuth().verifyIdToken(token);
    } catch (err) {
      // AppError (mis. 503 Firebase belum dikonfigurasi) diteruskan apa adanya.
      if (err instanceof AppError) throw err;
      throw new AppError(401, 'Token tidak valid atau kedaluwarsa.');
    }

    req.firebaseUser = {
      uid: decoded.uid,
      phone_number: decoded.phone_number,
      email: decoded.email,
    };

    req.user = await prisma.user.findUnique({
      where: { firebase_uid: decoded.uid },
    });

    next();
  },
);

/**
 * requireUser — pastikan user sudah register (ada record di DB).
 * Pakai setelah authenticate untuk route yang butuh profil lengkap.
 */
export const requireUser = (req: Request, _res: Response, next: NextFunction) => {
  if (!req.user) {
    throw new AppError(403, 'Profil belum lengkap. Selesaikan registrasi terlebih dahulu.');
  }
  next();
};
