import { createServer } from 'http';
import express from 'express';
import cors from 'cors';
import helmet from 'helmet';
import morgan from 'morgan';

import { env, isProd } from './config/env.js';
import { prisma } from './lib/prisma.js';
import { isFirebaseConfigured } from './lib/firebase-admin.js';
import { errorHandler, notFoundHandler } from './middleware/error.middleware.js';
import authRoutes from './routes/auth.routes.js';
import restaurantRoutes from './routes/restaurant.routes.js';
import menuRoutes from './routes/menu.routes.js';
import orderRoutes from './routes/order.routes.js';
import reviewRoutes from './routes/review.routes.js';
import promoRoutes from './routes/promo.routes.js';
import { initSocket } from './services/socket.service.js';

const app = express();

// --- Security & parsing middleware ---
app.use(helmet());
app.use(
  cors({
    origin: [env.CUSTOMER_APP_URL, env.DASHBOARD_URL].filter(Boolean) as string[],
    credentials: true,
  }),
);
app.use(express.json({ limit: '1mb' }));
app.use(express.urlencoded({ extended: true }));
app.use(morgan(isProd ? 'combined' : 'dev'));

// --- Health check ---
app.get('/health', async (_req, res) => {
  let db = 'unknown';
  try {
    await prisma.$queryRaw`SELECT 1`;
    db = 'connected';
  } catch {
    db = 'disconnected';
  }
  res.json({
    status: 'ok',
    service: 'hangat-api',
    env: env.NODE_ENV,
    db,
    firebase: isFirebaseConfigured ? 'configured' : 'not_configured',
    timestamp: new Date().toISOString(),
  });
});

// --- API routes ---
app.use('/auth', authRoutes);
app.use('/restaurants', restaurantRoutes);
app.use('/menu', menuRoutes);
app.use('/orders', orderRoutes);
app.use('/reviews', reviewRoutes);
app.use('/promo', promoRoutes);
// app.use('/payments', paymentRoutes); // Task 6 — Midtrans

// --- Error handling (harus paling akhir) ---
app.use(notFoundHandler);
app.use(errorHandler);

const httpServer = createServer(app);
initSocket(httpServer);

const server = httpServer.listen(env.PORT, () => {
  console.log(`🔥 Hangat API berjalan di http://localhost:${env.PORT} [${env.NODE_ENV}]`);
  console.log(`⚡ Socket.io aktif`);
  if (!isFirebaseConfigured) {
    console.warn(
      '⚠️  Firebase belum dikonfigurasi — /auth/* dan socket auth akan gagal. ' +
        'Set FIREBASE_PROJECT_ID, FIREBASE_CLIENT_EMAIL, FIREBASE_PRIVATE_KEY di .env.',
    );
  }
});

// --- Graceful shutdown ---
const shutdown = async (signal: string) => {
  console.log(`\n${signal} diterima — menutup server...`);
  server.close(async () => {
    await prisma.$disconnect();
    console.log('Server & koneksi DB ditutup. Bye 👋');
    process.exit(0);
  });
};

process.on('SIGINT', () => void shutdown('SIGINT'));
process.on('SIGTERM', () => void shutdown('SIGTERM'));
