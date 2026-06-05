import { Server, type Socket } from 'socket.io';
import type { Server as HttpServer } from 'http';
import { prisma } from '../lib/prisma.js';
import { getFirebaseAuth, isFirebaseConfigured } from '../lib/firebase-admin.js';

/**
 * Room naming convention:
 * - `restaurant:{restaurantId}` — restoran listen order baru
 * - `order:{orderId}`           — customer listen status update
 */
export type ServerEvents = {
  'order:new': (payload: OrderNewPayload) => void;
  'order:status_update': (payload: OrderStatusPayload) => void;
};

export type ClientEvents = {
  'join:order': (orderId: string) => void;
};

export type SocketData = {
  userId: string;
  restaurantId?: string; // ada kalau user adalah pemilik resto
};

export interface OrderNewPayload {
  order_id: string;
  restaurant_id: string;
  customer_name: string;
  total_price: number;
  items_count: number;
  created_at: string;
}

export interface OrderStatusPayload {
  order_id: string;
  status: string;
  updated_at: string;
}

let _io: Server<ClientEvents, ServerEvents, Record<string, never>, SocketData> | null = null;

export function initSocket(httpServer: HttpServer): Server {
  _io = new Server(httpServer, {
    cors: {
      origin: '*', // diperketat di prod via env
      methods: ['GET', 'POST'],
    },
    pingTimeout: 20000,
    pingInterval: 25000,
  });

  // --- Auth middleware ---
  _io.use(async (socket, next) => {
    const token = socket.handshake.auth?.token as string | undefined;

    if (!token) {
      return next(new Error('Token tidak ditemukan. Kirim { auth: { token } } saat connect.'));
    }

    if (!isFirebaseConfigured) {
      // Kalau Firebase belum dikonfigurasi, tolak koneksi dengan pesan jelas.
      return next(new Error('Firebase belum dikonfigurasi di server.'));
    }

    try {
      const decoded = await getFirebaseAuth().verifyIdToken(token);
      const user = await prisma.user.findUnique({ where: { firebase_uid: decoded.uid } });

      if (!user) return next(new Error('User belum terdaftar.'));

      socket.data.userId = user.id;

      // Cek apakah user adalah pemilik restoran
      const restaurant = await prisma.restaurant.findFirst({
        where: { owner_id: user.id },
        select: { id: true },
      });
      if (restaurant) socket.data.restaurantId = restaurant.id;

      next();
    } catch {
      next(new Error('Token tidak valid atau kedaluwarsa.'));
    }
  });

  // --- Connection handler ---
  _io.on('connection', (socket: Socket<ClientEvents, ServerEvents, Record<string, never>, SocketData>) => {
    const { userId, restaurantId } = socket.data;

    // Restoran otomatis join room-nya sendiri
    if (restaurantId) {
      void socket.join(`restaurant:${restaurantId}`);
    }

    // Customer join room order tertentu (dipanggil setelah POST /orders berhasil)
    socket.on('join:order', (orderId: string) => {
      // Validasi format cuid sederhana sebelum join
      if (typeof orderId === 'string' && orderId.length > 0 && orderId.length <= 32) {
        void socket.join(`order:${orderId}`);
      }
    });

    socket.on('disconnect', (reason) => {
      if (process.env.NODE_ENV !== 'production') {
        console.log(`[socket] disconnect — user:${userId} reason:${reason}`);
      }
    });
  });

  return _io;
}

/** Ambil instance io. Throw jika belum diinisialisasi. */
export function getIO(): Server {
  if (!_io) throw new Error('Socket.io belum diinisialisasi.');
  return _io;
}

// --- Emit helpers ---

/**
 * Emit ke room restoran saat order baru masuk.
 * Dipanggil dari order.controller setelah order berhasil dibuat.
 */
export function emitOrderNew(restaurantId: string, payload: OrderNewPayload) {
  try {
    getIO().to(`restaurant:${restaurantId}`).emit('order:new', payload);
  } catch {
    // io belum ready atau firebase belum dikonfigurasi — log & skip, jangan crash
    console.warn('[socket] emitOrderNew skipped — io not ready');
  }
}

/**
 * Emit ke room order saat status berubah.
 * Dipanggil dari order.controller saat PATCH /orders/:id/status.
 */
export function emitOrderStatusUpdate(orderId: string, payload: OrderStatusPayload) {
  try {
    getIO().to(`order:${orderId}`).emit('order:status_update', payload);
  } catch {
    console.warn('[socket] emitOrderStatusUpdate skipped — io not ready');
  }
}
