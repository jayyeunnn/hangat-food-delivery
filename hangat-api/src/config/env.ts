import 'dotenv/config';
import { z } from 'zod';

/**
 * Validasi & parsing environment variables saat startup.
 * Kalau ada yang kurang/salah, server fail-fast dengan pesan jelas
 * daripada error misterius di runtime.
 */
const envSchema = z.object({
  NODE_ENV: z.enum(['development', 'production', 'test']).default('development'),
  PORT: z.coerce.number().int().positive().default(4000),
  DATABASE_URL: z.string().min(1, 'DATABASE_URL wajib diisi'),
  DIRECT_URL: z.string().optional(), // dipakai prisma CLI untuk migrate

  // Integrasi pihak ketiga — opsional di fase scaffold, divalidasi penuh
  // saat fitur terkait diimplementasikan.
  FIREBASE_PROJECT_ID: z.string().optional(),
  FIREBASE_PRIVATE_KEY: z.string().optional(),
  FIREBASE_CLIENT_EMAIL: z.string().optional(),
  SUPABASE_URL: z.string().url().optional(),
  SUPABASE_SERVICE_KEY: z.string().optional(),
  MIDTRANS_SERVER_KEY: z.string().optional(),
  MIDTRANS_CLIENT_KEY: z.string().optional(),
  MIDTRANS_IS_PRODUCTION: z.coerce.boolean().default(false),
  GOOGLE_MAPS_API_KEY: z.string().optional(),

  CUSTOMER_APP_URL: z.string().optional(),
  DASHBOARD_URL: z.string().optional(),
});

const parsed = envSchema.safeParse(process.env);

if (!parsed.success) {
  console.error('❌ Environment variables tidak valid:');
  console.error(parsed.error.flatten().fieldErrors);
  process.exit(1);
}

export const env = parsed.data;
export const isProd = env.NODE_ENV === 'production';
