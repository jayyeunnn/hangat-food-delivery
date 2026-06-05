import type { User } from '@prisma/client';

/**
 * Augmentasi Express Request:
 * - firebaseUser: hasil decode Firebase ID token (selalu ada setelah authenticate)
 * - user: record User dari DB (bisa null bila belum register)
 */
declare global {
  namespace Express {
    interface Request {
      firebaseUser?: {
        uid: string;
        phone_number?: string;
        email?: string;
      };
      user?: User | null;
    }
  }
}

export {};
