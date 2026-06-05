import { PromoType, type Promo } from '@prisma/client';
import { prisma } from '../lib/prisma.js';
import { AppError } from '../middleware/error.middleware.js';

export interface PromoResult {
  promo: Promo;
  discount: number;
  delivery_fee_override: number | null; // null = tidak mengubah ongkir
}

/**
 * Validasi kode promo dan hitung nilai diskon.
 * Melempar AppError jika promo tidak valid.
 */
export async function validatePromo(
  code: string,
  subtotal: number,
  _originalDeliveryFee: number,
): Promise<PromoResult> {
  const promo = await prisma.promo.findUnique({ where: { code: code.toUpperCase() } });

  if (!promo || !promo.is_active) throw new AppError(400, `Kode promo "${code}" tidak valid.`);
  if (promo.expires_at && promo.expires_at < new Date()) {
    throw new AppError(400, `Kode promo "${code}" sudah kedaluwarsa.`);
  }
  if (subtotal < promo.min_order) {
    throw new AppError(
      400,
      `Minimum order Rp ${promo.min_order.toLocaleString('id-ID')} untuk promo ini.`,
    );
  }
  if (promo.max_uses !== null && promo.used_count >= promo.max_uses) {
    throw new AppError(400, `Kuota promo "${code}" sudah habis.`);
  }

  let discount = 0;
  let delivery_fee_override: number | null = null;

  switch (promo.type) {
    case PromoType.PERCENTAGE:
      discount = Math.floor((subtotal * promo.value) / 100);
      break;
    case PromoType.FIXED:
      discount = Math.min(promo.value, subtotal); // tidak boleh melebihi subtotal
      break;
    case PromoType.FREE_DELIVERY:
      delivery_fee_override = 0;
      break;
  }

  return { promo, discount, delivery_fee_override };
}

/** Increment used_count setelah order berhasil dibuat. */
export async function incrementPromoUsage(promoId: string) {
  await prisma.promo.update({
    where: { id: promoId },
    data: { used_count: { increment: 1 } },
  });
}
