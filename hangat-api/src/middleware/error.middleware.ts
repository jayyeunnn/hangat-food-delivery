import type { NextFunction, Request, Response } from 'express';
import { ZodError } from 'zod';
import { Prisma } from '@prisma/client';
import { isProd } from '../config/env.js';

/**
 * AppError — error operasional yang sudah kita antisipasi
 * (mis. 404 Not Found, 403 Forbidden). Lempar dari controller/service.
 */
export class AppError extends Error {
  constructor(
    public statusCode: number,
    message: string,
    public details?: unknown,
  ) {
    super(message);
    this.name = 'AppError';
  }
}

/** Handler untuk route yang tidak terdaftar. */
export function notFoundHandler(req: Request, res: Response) {
  res.status(404).json({
    error: 'NOT_FOUND',
    message: `Route ${req.method} ${req.originalUrl} tidak ditemukan`,
  });
}

/**
 * Centralized error handler. Semua error (sync & async via next(err))
 * bermuara di sini agar response konsisten.
 */
export function errorHandler(
  err: unknown,
  _req: Request,
  res: Response,
  // eslint-disable-next-line @typescript-eslint/no-unused-vars
  _next: NextFunction,
) {
  // Validasi Zod → 400
  if (err instanceof ZodError) {
    return res.status(400).json({
      error: 'VALIDATION_ERROR',
      message: 'Input tidak valid',
      details: err.flatten().fieldErrors,
    });
  }

  // Error operasional yang kita lempar sendiri
  if (err instanceof AppError) {
    return res.status(err.statusCode).json({
      error: err.name,
      message: err.message,
      ...(err.details ? { details: err.details } : {}),
    });
  }

  // Prisma — known request errors (mis. unique constraint P2002)
  if (err instanceof Prisma.PrismaClientKnownRequestError) {
    if (err.code === 'P2002') {
      return res.status(409).json({
        error: 'CONFLICT',
        message: 'Data sudah ada (unique constraint)',
        details: err.meta?.target,
      });
    }
    if (err.code === 'P2025') {
      return res.status(404).json({ error: 'NOT_FOUND', message: 'Data tidak ditemukan' });
    }
  }

  // Fallback — error tak terduga → 500
  console.error('[UNHANDLED ERROR]', err);
  return res.status(500).json({
    error: 'INTERNAL_SERVER_ERROR',
    message: 'Terjadi kesalahan pada server',
    ...(isProd ? {} : { stack: err instanceof Error ? err.stack : String(err) }),
  });
}
