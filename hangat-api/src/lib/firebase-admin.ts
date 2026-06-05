import admin from 'firebase-admin';
import { env } from '../config/env.js';
import { AppError } from '../middleware/error.middleware.js';

/**
 * Firebase Admin — lazy init.
 * Selama kredensial belum diisi (FIREBASE_*), app tetap boot normal;
 * baru saat endpoint auth dipakai, getFirebaseAuth() melempar 503
 * dengan pesan jelas.
 */
export const isFirebaseConfigured = Boolean(
  env.FIREBASE_PROJECT_ID && env.FIREBASE_CLIENT_EMAIL && env.FIREBASE_PRIVATE_KEY,
);

let initialized = false;

function ensureInitialized() {
  if (initialized) return;
  if (!isFirebaseConfigured) {
    throw new AppError(
      503,
      'Firebase belum dikonfigurasi. Set FIREBASE_PROJECT_ID, FIREBASE_CLIENT_EMAIL, dan FIREBASE_PRIVATE_KEY di .env.',
    );
  }

  admin.initializeApp({
    credential: admin.credential.cert({
      projectId: env.FIREBASE_PROJECT_ID,
      clientEmail: env.FIREBASE_CLIENT_EMAIL,
      // Private key dari .env biasanya punya literal "\n" → ubah ke newline asli.
      privateKey: env.FIREBASE_PRIVATE_KEY!.replace(/\\n/g, '\n'),
    }),
  });
  initialized = true;
}

/** Ambil instance Firebase Auth (init on first use). */
export function getFirebaseAuth() {
  ensureInitialized();
  return admin.auth();
}

/** Ambil instance Firebase Messaging untuk FCM (dipakai pada task notif). */
export function getFirebaseMessaging() {
  ensureInitialized();
  return admin.messaging();
}
