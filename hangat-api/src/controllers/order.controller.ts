import type { Request, Response } from 'express';
import { z } from 'zod';
import { OrderStatus, type Prisma } from '@prisma/client';
import { prisma } from '../lib/prisma.js';
import { AppError } from '../middleware/error.middleware.js';
import { haversineKm, deliveryFee } from '../utils/haversine.js';
import { validatePromo, incrementPromoUsage } from '../services/promo.service.js';
import { emitOrderNew, emitOrderStatusUpdate } from '../services/socket.service.js';

// ---------- Schemas ----------

const orderItemInput = z.object({
  menu_item_id: z.string().cuid(),
  quantity: z.number().int().min(1).max(99),
  notes: z.string().trim().max(200).optional(),
});

export const createOrderSchema = z
  .object({
    restaurant_id: z.string().cuid(),
    address_id: z.string().cuid(),
    items: z.array(orderItemInput).min(1, 'Minimal 1 item'),
    payment_method: z.enum(['QRIS', 'BANK_TRANSFER', 'CREDIT_CARD', 'CASH']),
    promo_code: z.string().trim().toUpperCase().optional(),
    notes: z.string().trim().max(500).optional(),
  })
  .strict();

export const updateStatusSchema = z
  .object({
    status: z.nativeEnum(OrderStatus),
  })
  .strict();

const listOrderQuerySchema = z.object({
  status: z.nativeEnum(OrderStatus).optional(),
  limit: z.coerce.number().int().min(1).max(50).default(20),
  offset: z.coerce.number().int().min(0).default(0),
});

const restaurantOrderQuerySchema = z.object({
  status: z.nativeEnum(OrderStatus).optional(),
  date: z.enum(['today', 'week', 'month']).optional(),
  limit: z.coerce.number().int().min(1).max(50).default(20),
  offset: z.coerce.number().int().min(0).default(0),
});

// ---------- State machine ----------

/**
 * Transisi status yang diizinkan per aktor.
 * Customer: hanya bisa cancel (PENDING → CANCELLED).
 * Owner: PENDING→CONFIRMED, CONFIRMED→PREPARING.
 * Driver/sistem (MVP manual): PREPARING→PICKED_UP, PICKED_UP→DELIVERED.
 */
const VALID_TRANSITIONS: Record<OrderStatus, OrderStatus[]> = {
  PENDING: [OrderStatus.CONFIRMED, OrderStatus.CANCELLED],
  CONFIRMED: [OrderStatus.PREPARING, OrderStatus.CANCELLED],
  PREPARING: [OrderStatus.PICKED_UP, OrderStatus.CANCELLED],
  PICKED_UP: [OrderStatus.DELIVERED],
  DELIVERED: [],
  CANCELLED: [],
};

// ---------- Controllers ----------

/**
 * POST /orders
 * Buat order baru. Logika utama:
 * 1. Validasi resto buka, alamat milik customer, semua item tersedia + 1 resto
 * 2. Snapshot harga dari DB (bukan dari klien)
 * 3. Hitung ongkir (Haversine)
 * 4. Validasi & apply promo
 * 5. Buat Order + OrderItems dalam satu transaksi DB
 */
export async function createOrder(req: Request, res: Response) {
  const body = req.body as z.infer<typeof createOrderSchema>;
  const customerId = req.user!.id;

  // Validasi restoran
  const restaurant = await prisma.restaurant.findUnique({ where: { id: body.restaurant_id } });
  if (!restaurant) throw new AppError(404, 'Restoran tidak ditemukan.');
  if (!restaurant.is_open) throw new AppError(400, 'Restoran sedang tutup.');

  // Validasi alamat milik customer
  const address = await prisma.address.findUnique({ where: { id: body.address_id } });
  if (!address || address.user_id !== customerId) {
    throw new AppError(400, 'Alamat tidak ditemukan atau bukan milik Anda.');
  }

  // Snapshot item — ambil harga & nama dari DB, bukan dari klien
  const menuItemIds = body.items.map((i) => i.menu_item_id);
  const menuItems = await prisma.menuItem.findMany({
    where: { id: { in: menuItemIds }, restaurant_id: body.restaurant_id },
  });

  if (menuItems.length !== menuItemIds.length) {
    throw new AppError(400, 'Beberapa menu item tidak ditemukan atau bukan dari restoran ini.');
  }

  const unavailable = menuItems.filter((m) => !m.is_available);
  if (unavailable.length > 0) {
    throw new AppError(
      400,
      `Item tidak tersedia: ${unavailable.map((m) => m.name).join(', ')}.`,
    );
  }

  const menuMap = new Map(menuItems.map((m) => [m.id, m]));

  // Hitung subtotal dari harga snapshot DB
  const orderItemsData: Prisma.OrderItemCreateManyOrderInput[] = body.items.map((i) => {
    const item = menuMap.get(i.menu_item_id)!;
    return {
      menu_item_id: item.id,
      name: item.name,
      price: item.price,
      quantity: i.quantity,
      notes: i.notes ?? null,
    };
  });

  const subtotal = orderItemsData.reduce((sum, i) => sum + i.price * i.quantity, 0);

  // Hitung ongkir berdasarkan jarak alamat customer ke restoran
  const distanceKm = haversineKm(address.latitude, address.longitude, restaurant.latitude, restaurant.longitude);
  let fee = deliveryFee(distanceKm);

  // Validasi dan apply promo
  let discount = 0;
  let appliedPromoId: string | undefined;

  if (body.promo_code) {
    const result = await validatePromo(body.promo_code, subtotal, fee);
    discount = result.discount;
    if (result.delivery_fee_override !== null) fee = result.delivery_fee_override;
    appliedPromoId = result.promo.id;
  }

  const totalPrice = subtotal + fee - discount;

  // Buat order + items dalam satu transaksi
  const order = await prisma.$transaction(async (tx) => {
    const newOrder = await tx.order.create({
      data: {
        customer_id: customerId,
        restaurant_id: body.restaurant_id,
        address_id: body.address_id,
        status: OrderStatus.PENDING,
        total_price: totalPrice,
        delivery_fee: fee,
        discount,
        promo_code: body.promo_code ?? null,
        notes: body.notes ?? null,
        payment_method: body.payment_method,
        payment_status: 'PENDING',
        items: { createMany: { data: orderItemsData } },
      },
      include: { items: true, address: true },
    });

    if (appliedPromoId) await incrementPromoUsage(appliedPromoId);

    return newOrder;
  });

  // Emit real-time ke dapur resto
  emitOrderNew(order.restaurant_id, {
    order_id: order.id,
    restaurant_id: order.restaurant_id,
    customer_name: req.user!.name,
    total_price: order.total_price,
    items_count: order.items.reduce((sum, i) => sum + i.quantity, 0),
    created_at: order.created_at.toISOString(),
  });

  return res.status(201).json({ data: order });
}

/**
 * GET /orders
 * List order milik customer yang sedang login.
 */
export async function listOrders(req: Request, res: Response) {
  const q = listOrderQuerySchema.parse(req.query);

  const orders = await prisma.order.findMany({
    where: {
      customer_id: req.user!.id,
      ...(q.status ? { status: q.status } : {}),
    },
    include: {
      restaurant: { select: { id: true, name: true, image_url: true } },
      items: true,
    },
    orderBy: { created_at: 'desc' },
    take: q.limit,
    skip: q.offset,
  });

  const total = await prisma.order.count({
    where: { customer_id: req.user!.id, ...(q.status ? { status: q.status } : {}) },
  });

  return res.json({ data: orders, total });
}

/**
 * GET /orders/:id
 * Detail order — customer hanya bisa lihat ordernya sendiri.
 */
export async function getOrder(req: Request, res: Response) {
  const order = await prisma.order.findUnique({
    where: { id: req.params.id },
    include: {
      restaurant: { select: { id: true, name: true, image_url: true, address: true } },
      items: true,
      address: true,
      driver: { select: { id: true, name: true, phone: true } },
      review: true,
    },
  });

  if (!order) throw new AppError(404, 'Order tidak ditemukan.');
  if (order.customer_id !== req.user!.id) throw new AppError(403, 'Bukan order Anda.');

  return res.json({ data: order });
}

/**
 * PATCH /orders/:id/status
 * Update status order. Validasi state machine — transisi tak valid ditolak.
 * Aktor ditentukan dari role user yang login.
 */
export async function updateOrderStatus(req: Request, res: Response) {
  const { status: newStatus } = req.body as z.infer<typeof updateStatusSchema>;
  const user = req.user!;

  const order = await prisma.order.findUnique({ where: { id: req.params.id } });
  if (!order) throw new AppError(404, 'Order tidak ditemukan.');

  // Verifikasi akses: customer (untuk cancel), owner resto, atau driver
  const isCustomer = order.customer_id === user.id;
  const isDriver = order.driver_id === user.id;
  const isRestaurantOwner = await prisma.restaurant
    .findFirst({ where: { id: order.restaurant_id, owner_id: user.id } })
    .then(Boolean);

  if (!isCustomer && !isDriver && !isRestaurantOwner) {
    throw new AppError(403, 'Tidak punya akses ke order ini.');
  }

  // Customer hanya boleh cancel, itu pun hanya saat PENDING
  if (isCustomer && !isRestaurantOwner && !isDriver) {
    if (newStatus !== OrderStatus.CANCELLED) {
      throw new AppError(403, 'Customer hanya bisa membatalkan order.');
    }
    if (order.status !== OrderStatus.PENDING) {
      throw new AppError(400, 'Hanya order berstatus PENDING yang bisa dibatalkan oleh customer.');
    }
  }

  // Validasi state machine
  const allowed = VALID_TRANSITIONS[order.status];
  if (!allowed.includes(newStatus)) {
    throw new AppError(
      400,
      `Tidak bisa mengubah status dari ${order.status} ke ${newStatus}.`,
    );
  }

  const updated = await prisma.order.update({
    where: { id: order.id },
    data: { status: newStatus, updated_at: new Date() },
  });

  // Emit status update ke customer yang subscribe room order ini
  emitOrderStatusUpdate(order.id, {
    order_id: updated.id,
    status: updated.status,
    updated_at: updated.updated_at.toISOString(),
  });

  return res.json({ data: { id: updated.id, status: updated.status } });
}

/**
 * POST /orders/:id/cancel
 * Shortcut cancel untuk customer — hanya saat PENDING.
 */
export async function cancelOrder(req: Request, res: Response) {
  const order = await prisma.order.findUnique({ where: { id: req.params.id } });
  if (!order) throw new AppError(404, 'Order tidak ditemukan.');
  if (order.customer_id !== req.user!.id) throw new AppError(403, 'Bukan order Anda.');
  if (order.status !== OrderStatus.PENDING) {
    throw new AppError(400, 'Hanya order PENDING yang bisa dibatalkan.');
  }

  const updated = await prisma.order.update({
    where: { id: order.id },
    data: { status: OrderStatus.CANCELLED },
  });

  return res.json({ data: { id: updated.id, status: updated.status } });
}

/**
 * GET /restaurants/:id/orders
 * Incoming & riwayat order untuk pemilik restoran.
 */
export async function listRestaurantOrders(req: Request, res: Response) {
  const q = restaurantOrderQuerySchema.parse(req.query);

  // Pastikan user adalah pemilik restoran ini
  const restaurant = await prisma.restaurant.findFirst({
    where: { id: req.params.id, owner_id: req.user!.id },
  });
  if (!restaurant) throw new AppError(403, 'Bukan pemilik restoran ini.');

  // Filter tanggal
  let dateFilter: Prisma.OrderWhereInput = {};
  const now = new Date();
  if (q.date === 'today') {
    const start = new Date(now); start.setHours(0, 0, 0, 0);
    const end = new Date(now); end.setHours(23, 59, 59, 999);
    dateFilter = { created_at: { gte: start, lte: end } };
  } else if (q.date === 'week') {
    const start = new Date(now); start.setDate(now.getDate() - 7);
    dateFilter = { created_at: { gte: start } };
  } else if (q.date === 'month') {
    const start = new Date(now); start.setDate(now.getDate() - 30);
    dateFilter = { created_at: { gte: start } };
  }

  const where: Prisma.OrderWhereInput = {
    restaurant_id: restaurant.id,
    ...(q.status ? { status: q.status } : {}),
    ...dateFilter,
  };

  const [orders, total] = await prisma.$transaction([
    prisma.order.findMany({
      where,
      include: {
        customer: { select: { id: true, name: true, phone: true, avatar_url: true } },
        items: true,
        address: true,
      },
      orderBy: { created_at: 'desc' },
      take: q.limit,
      skip: q.offset,
    }),
    prisma.order.count({ where }),
  ]);

  return res.json({ data: orders, total });
}
