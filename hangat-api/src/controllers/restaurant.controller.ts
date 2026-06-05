import type { Request, Response } from 'express';
import { z } from 'zod';
import { prisma } from '../lib/prisma.js';
import { AppError } from '../middleware/error.middleware.js';
import { haversineKm, deliveryFee } from '../utils/haversine.js';

// ---------- Schemas ----------

export const listQuerySchema = z.object({
  lat: z.coerce.number().min(-90).max(90).optional(),
  lng: z.coerce.number().min(-180).max(180).optional(),
  search: z.string().trim().max(100).optional(),
  category: z.string().trim().max(60).optional(),
  limit: z.coerce.number().int().min(1).max(50).default(20),
  offset: z.coerce.number().int().min(0).default(0),
});

export const updateRestaurantSchema = z
  .object({
    name: z.string().trim().min(2).max(100).optional(),
    description: z.string().trim().max(500).nullable().optional(),
    image_url: z.string().url().nullable().optional(),
    address: z.string().trim().min(5).max(200).optional(),
    latitude: z.number().min(-90).max(90).optional(),
    longitude: z.number().min(-180).max(180).optional(),
  })
  .strict()
  .refine((d) => Object.keys(d).length > 0, { message: 'Tidak ada field untuk diperbarui' });

// ---------- Controllers ----------

/**
 * GET /restaurants
 * List restoran yang buka. Kalau ada lat/lng, urutkan berdasarkan jarak
 * dan sertakan `distance_km` + `delivery_fee` di setiap item.
 */
export async function listRestaurants(req: Request, res: Response) {
  const q = listQuerySchema.parse(req.query);
  const hasLocation = q.lat !== undefined && q.lng !== undefined;

  const restaurants = await prisma.restaurant.findMany({
    where: {
      is_open: true,
      ...(q.search
        ? {
            OR: [
              { name: { contains: q.search, mode: 'insensitive' } },
              { description: { contains: q.search, mode: 'insensitive' } },
            ],
          }
        : {}),
      ...(q.category
        ? { categories: { some: { name: { equals: q.category, mode: 'insensitive' } } } }
        : {}),
    },
    include: {
      categories: { orderBy: { sort_order: 'asc' } },
    },
    orderBy: { created_at: 'desc' },
  });

  // Hitung jarak, filter >20 km, urutkan terdekat
  const enriched = restaurants
    .map((r) => {
      if (!hasLocation) return { ...r, distance_km: null, delivery_fee: null };
      const km = haversineKm(q.lat!, q.lng!, r.latitude, r.longitude);
      return { ...r, distance_km: parseFloat(km.toFixed(2)), delivery_fee: deliveryFee(km) };
    })
    .filter((r) => r.distance_km === null || r.distance_km <= 20)
    .sort((a, b) => {
      if (a.distance_km === null || b.distance_km === null) return 0;
      return a.distance_km - b.distance_km;
    })
    .slice(q.offset, q.offset + q.limit);

  return res.json({ data: enriched, total: enriched.length });
}

/**
 * GET /restaurants/:id
 * Detail restoran (termasuk semua kategori menu).
 */
export async function getRestaurant(req: Request, res: Response) {
  const { lat, lng } = z
    .object({ lat: z.coerce.number().optional(), lng: z.coerce.number().optional() })
    .parse(req.query);
  const hasLocation = lat !== undefined && lng !== undefined;

  const restaurant = await prisma.restaurant.findUnique({
    where: { id: req.params.id },
    include: { categories: { orderBy: { sort_order: 'asc' } } },
  });
  if (!restaurant) throw new AppError(404, 'Restoran tidak ditemukan.');

  const distance_km = hasLocation
    ? parseFloat(haversineKm(lat!, lng!, restaurant.latitude, restaurant.longitude).toFixed(2))
    : null;

  return res.json({
    data: {
      ...restaurant,
      distance_km,
      delivery_fee: distance_km !== null ? deliveryFee(distance_km) : null,
    },
  });
}

/**
 * GET /restaurants/:id/menu
 * Semua menu item dikelompokkan per kategori.
 */
export async function getRestaurantMenu(req: Request, res: Response) {
  const restaurant = await prisma.restaurant.findUnique({ where: { id: req.params.id } });
  if (!restaurant) throw new AppError(404, 'Restoran tidak ditemukan.');

  const categories = await prisma.menuCategory.findMany({
    where: { restaurant_id: restaurant.id },
    orderBy: { sort_order: 'asc' },
    include: {
      menu_items: {
        orderBy: { name: 'asc' },
      },
    },
  });

  // Item tanpa kategori
  const uncategorized = await prisma.menuItem.findMany({
    where: { restaurant_id: restaurant.id, category_id: null },
    orderBy: { name: 'asc' },
  });

  return res.json({
    restaurant_id: restaurant.id,
    categories: categories.map((c) => ({
      id: c.id,
      name: c.name,
      sort_order: c.sort_order,
      items: c.menu_items,
    })),
    uncategorized,
  });
}

/**
 * PUT /restaurants/:id
 * Update info restoran — hanya bisa dilakukan oleh pemilik (owner_id).
 */
export async function updateRestaurant(req: Request, res: Response) {
  const restaurant = await prisma.restaurant.findUnique({ where: { id: req.params.id } });
  if (!restaurant) throw new AppError(404, 'Restoran tidak ditemukan.');
  if (restaurant.owner_id !== req.user!.id) {
    throw new AppError(403, 'Bukan pemilik restoran ini.');
  }

  const body = req.body as z.infer<typeof updateRestaurantSchema>;
  const updated = await prisma.restaurant.update({
    where: { id: restaurant.id },
    data: body,
  });

  return res.json({ data: updated });
}

/**
 * PATCH /restaurants/:id/toggle
 * Buka/tutup toko — hanya pemilik.
 */
export async function toggleRestaurant(req: Request, res: Response) {
  const restaurant = await prisma.restaurant.findUnique({ where: { id: req.params.id } });
  if (!restaurant) throw new AppError(404, 'Restoran tidak ditemukan.');
  if (restaurant.owner_id !== req.user!.id) {
    throw new AppError(403, 'Bukan pemilik restoran ini.');
  }

  const updated = await prisma.restaurant.update({
    where: { id: restaurant.id },
    data: { is_open: !restaurant.is_open },
  });

  return res.json({ data: { id: updated.id, is_open: updated.is_open } });
}
