import type { Request, Response } from 'express';
import { z } from 'zod';
import { OrderStatus } from '@prisma/client';
import { prisma } from '../lib/prisma.js';
import { AppError } from '../middleware/error.middleware.js';

// ---------- Schemas ----------

export const createReviewSchema = z
  .object({
    order_id: z.string().cuid(),
    rating: z.number().int().min(1).max(5),
    comment: z.string().trim().max(500).optional(),
  })
  .strict();

const listReviewQuerySchema = z.object({
  limit: z.coerce.number().int().min(1).max(50).default(20),
  offset: z.coerce.number().int().min(0).default(0),
});

// ---------- Controllers ----------

/**
 * POST /reviews
 * Submit review untuk order yang sudah DELIVERED.
 * Satu order hanya bisa di-review satu kali (order_id unique di tabel reviews).
 * Setelah review tersimpan, update rata-rata rating + total_reviews di restoran.
 */
export async function createReview(req: Request, res: Response) {
  const body = req.body as z.infer<typeof createReviewSchema>;
  const customerId = req.user!.id;

  // Validasi order: milik customer, sudah DELIVERED
  const order = await prisma.order.findUnique({ where: { id: body.order_id } });
  if (!order) throw new AppError(404, 'Order tidak ditemukan.');
  if (order.customer_id !== customerId) throw new AppError(403, 'Bukan order Anda.');
  if (order.status !== OrderStatus.DELIVERED) {
    throw new AppError(400, 'Hanya order yang sudah tiba (DELIVERED) yang bisa di-review.');
  }

  // Cek sudah pernah review atau belum (P2002 juga akan ditangkap error handler,
  // tapi pesan eksplisit lebih baik UX-nya)
  const existing = await prisma.review.findUnique({ where: { order_id: body.order_id } });
  if (existing) throw new AppError(409, 'Order ini sudah pernah di-review.');

  // Buat review + update rating restoran dalam satu transaksi
  const review = await prisma.$transaction(async (tx) => {
    const newReview = await tx.review.create({
      data: {
        order_id: body.order_id,
        customer_id: customerId,
        restaurant_id: order.restaurant_id,
        rating: body.rating,
        comment: body.comment ?? null,
      },
    });

    // Hitung ulang rata-rata rating dari semua review restoran ini
    const agg = await tx.review.aggregate({
      where: { restaurant_id: order.restaurant_id },
      _avg: { rating: true },
      _count: { rating: true },
    });

    await tx.restaurant.update({
      where: { id: order.restaurant_id },
      data: {
        rating: parseFloat((agg._avg.rating ?? 0).toFixed(1)),
        total_reviews: agg._count.rating,
      },
    });

    return newReview;
  });

  return res.status(201).json({ data: review });
}

/**
 * GET /restaurants/:id/reviews
 * List review untuk satu restoran, diurutkan dari terbaru.
 */
export async function listReviews(req: Request, res: Response) {
  const q = listReviewQuerySchema.parse(req.query);

  const restaurant = await prisma.restaurant.findUnique({ where: { id: req.params.id } });
  if (!restaurant) throw new AppError(404, 'Restoran tidak ditemukan.');

  const [reviews, total] = await prisma.$transaction([
    prisma.review.findMany({
      where: { restaurant_id: restaurant.id },
      include: {
        customer: { select: { id: true, name: true, avatar_url: true } },
      },
      orderBy: { created_at: 'desc' },
      take: q.limit,
      skip: q.offset,
    }),
    prisma.review.count({ where: { restaurant_id: restaurant.id } }),
  ]);

  return res.json({
    restaurant_id: restaurant.id,
    average_rating: restaurant.rating,
    total_reviews: restaurant.total_reviews,
    data: reviews,
    total,
  });
}
