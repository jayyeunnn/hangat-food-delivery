import type { Request, Response } from 'express';
import { z } from 'zod';
import { prisma } from '../lib/prisma.js';
import { AppError } from '../middleware/error.middleware.js';

const phoneRegex = /^\+?[1-9]\d{7,14}$/; // E.164 sederhana

export const registerSchema = z
  .object({
    name: z.string().trim().min(2, 'Nama minimal 2 karakter').max(60),
    email: z.string().email().optional(),
    avatar_url: z.string().url().optional(),
    phone: z.string().regex(phoneRegex, 'Format nomor HP tidak valid').optional(),
    fcm_token: z.string().min(1).optional(),
  })
  .strict();

export const updateProfileSchema = z
  .object({
    name: z.string().trim().min(2).max(60).optional(),
    avatar_url: z.string().url().nullable().optional(),
    fcm_token: z.string().min(1).optional(),
  })
  .strict()
  .refine((d) => Object.keys(d).length > 0, { message: 'Tidak ada field untuk diperbarui' });

/**
 * POST /auth/verify
 * Verifikasi ID token (via middleware authenticate) lalu beri tahu klien
 * apakah user sudah terdaftar atau perlu melengkapi profil.
 */
export async function verify(req: Request, res: Response) {
  if (req.user) {
    return res.json({ registered: true, user: req.user });
  }
  return res.json({
    registered: false,
    firebase_uid: req.firebaseUser!.uid,
    phone: req.firebaseUser!.phone_number ?? null,
    email: req.firebaseUser!.email ?? null,
  });
}

/**
 * POST /auth/register
 * Lengkapi profil setelah OTP. Membuat record User baru.
 * Role selalu CUSTOMER pada self-register (RESTAURANT/ADMIN di-assign manual).
 */
export async function register(req: Request, res: Response) {
  const fb = req.firebaseUser!;
  const body = req.body as z.infer<typeof registerSchema>;

  if (req.user) {
    throw new AppError(409, 'User sudah terdaftar.');
  }

  // Nomor HP: utamakan dari token (hasil OTP), fallback ke body.
  const phone = fb.phone_number ?? body.phone;
  if (!phone) {
    throw new AppError(400, 'Nomor HP tidak ditemukan pada token maupun body.');
  }

  const user = await prisma.user.create({
    data: {
      firebase_uid: fb.uid,
      name: body.name,
      phone,
      email: body.email ?? fb.email ?? null,
      avatar_url: body.avatar_url ?? null,
      fcm_token: body.fcm_token ?? null,
      // role default CUSTOMER (dari schema)
    },
  });

  return res.status(201).json({ user });
}

/**
 * PUT /auth/profile
 * Update nama, foto, atau fcm_token milik user yang sedang login.
 */
export async function updateProfile(req: Request, res: Response) {
  const body = req.body as z.infer<typeof updateProfileSchema>;

  const user = await prisma.user.update({
    where: { id: req.user!.id },
    data: {
      ...(body.name !== undefined ? { name: body.name } : {}),
      ...(body.avatar_url !== undefined ? { avatar_url: body.avatar_url } : {}),
      ...(body.fcm_token !== undefined ? { fcm_token: body.fcm_token } : {}),
    },
  });

  return res.json({ user });
}
