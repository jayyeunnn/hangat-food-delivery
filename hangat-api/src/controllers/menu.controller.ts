import type { Request, Response } from 'express';
import { z } from 'zod';
import { prisma } from '../lib/prisma.js';
import { AppError } from '../middleware/error.middleware.js';

// ---------- Schemas ----------

export const createMenuItemSchema = z
  .object({
    name: z.string().trim().min(2).max(100),
    description: z.string().trim().max(500).nullable().optional(),
    price: z.number().int().positive('Harga harus bilangan bulat positif'),
    image_url: z.string().url().nullable().optional(),
    category_id: z.string().cuid().nullable().optional(),
    is_available: z.boolean().default(true),
  })
  .strict();

export const updateMenuItemSchema = z
  .object({
    name: z.string().trim().min(2).max(100).optional(),
    description: z.string().trim().max(500).nullable().optional(),
    price: z.number().int().positive().optional(),
    image_url: z.string().url().nullable().optional(),
    category_id: z.string().cuid().nullable().optional(),
    is_available: z.boolean().optional(),
  })
  .strict()
  .refine((d) => Object.keys(d).length > 0, { message: 'Tidak ada field untuk diperbarui' });

export const createCategorySchema = z
  .object({
    name: z.string().trim().min(1).max(60),
    sort_order: z.number().int().min(0).default(0),
  })
  .strict();

// ---------- Helpers ----------

async function assertOwner(restaurantId: string, userId: string) {
  const restaurant = await prisma.restaurant.findUnique({ where: { id: restaurantId } });
  if (!restaurant) throw new AppError(404, 'Restoran tidak ditemukan.');
  if (restaurant.owner_id !== userId) throw new AppError(403, 'Bukan pemilik restoran ini.');
  return restaurant;
}

async function assertMenuOwner(itemId: string, userId: string) {
  const item = await prisma.menuItem.findUnique({ where: { id: itemId } });
  if (!item) throw new AppError(404, 'Menu item tidak ditemukan.');
  await assertOwner(item.restaurant_id, userId);
  return item;
}

// ---------- Menu Item Controllers ----------

/**
 * POST /restaurants/:id/menu
 * Tambah menu item baru — hanya pemilik.
 */
export async function createMenuItem(req: Request, res: Response) {
  await assertOwner(req.params.id, req.user!.id);
  const body = req.body as z.infer<typeof createMenuItemSchema>;

  // Validasi category_id milik restoran yang sama
  if (body.category_id) {
    const cat = await prisma.menuCategory.findUnique({ where: { id: body.category_id } });
    if (!cat || cat.restaurant_id !== req.params.id) {
      throw new AppError(400, 'Kategori tidak ditemukan atau bukan milik restoran ini.');
    }
  }

  const item = await prisma.menuItem.create({
    data: { ...body, restaurant_id: req.params.id },
  });

  return res.status(201).json({ data: item });
}

/**
 * PUT /menu/:itemId
 * Edit menu item — hanya pemilik restoran terkait.
 */
export async function updateMenuItem(req: Request, res: Response) {
  const item = await assertMenuOwner(req.params.itemId, req.user!.id);
  const body = req.body as z.infer<typeof updateMenuItemSchema>;

  if (body.category_id) {
    const cat = await prisma.menuCategory.findUnique({ where: { id: body.category_id } });
    if (!cat || cat.restaurant_id !== item.restaurant_id) {
      throw new AppError(400, 'Kategori tidak valid untuk restoran ini.');
    }
  }

  const updated = await prisma.menuItem.update({ where: { id: item.id }, data: body });
  return res.json({ data: updated });
}

/**
 * DELETE /menu/:itemId
 * Hapus menu item — hanya pemilik.
 */
export async function deleteMenuItem(req: Request, res: Response) {
  const item = await assertMenuOwner(req.params.itemId, req.user!.id);
  await prisma.menuItem.delete({ where: { id: item.id } });
  return res.json({ message: 'Menu item berhasil dihapus.' });
}

/**
 * PATCH /menu/:itemId/toggle
 * Aktif / nonaktif menu item — hanya pemilik.
 */
export async function toggleMenuItem(req: Request, res: Response) {
  const item = await assertMenuOwner(req.params.itemId, req.user!.id);
  const updated = await prisma.menuItem.update({
    where: { id: item.id },
    data: { is_available: !item.is_available },
  });
  return res.json({ data: { id: updated.id, is_available: updated.is_available } });
}

// ---------- Category Controllers ----------

/**
 * POST /restaurants/:id/categories
 * Tambah kategori menu — hanya pemilik.
 */
export async function createCategory(req: Request, res: Response) {
  await assertOwner(req.params.id, req.user!.id);
  const body = req.body as z.infer<typeof createCategorySchema>;
  const category = await prisma.menuCategory.create({
    data: { ...body, restaurant_id: req.params.id },
  });
  return res.status(201).json({ data: category });
}

/**
 * DELETE /restaurants/:id/categories/:categoryId
 * Hapus kategori — item di dalamnya jadi uncategorized (category_id → null).
 */
export async function deleteCategory(req: Request, res: Response) {
  await assertOwner(req.params.id, req.user!.id);
  const cat = await prisma.menuCategory.findUnique({ where: { id: req.params.categoryId } });
  if (!cat || cat.restaurant_id !== req.params.id) {
    throw new AppError(404, 'Kategori tidak ditemukan.');
  }

  // Nullify category_id pada item yang memakai kategori ini
  await prisma.menuItem.updateMany({
    where: { category_id: cat.id },
    data: { category_id: null },
  });
  await prisma.menuCategory.delete({ where: { id: cat.id } });

  return res.json({ message: 'Kategori berhasil dihapus.' });
}
