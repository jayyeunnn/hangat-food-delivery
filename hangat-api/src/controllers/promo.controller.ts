import type { Request, Response } from 'express';
import { z } from 'zod';
import { validatePromo } from '../services/promo.service.js';

export const validatePromoSchema = z
  .object({
    code: z.string().trim().min(1).max(30).toUpperCase(),
    subtotal: z.number().int().positive('Subtotal harus bilangan bulat positif'),
    delivery_fee: z.number().int().min(0),
  })
  .strict();

/**
 * POST /promo/validate
 * Validasi kode promo sebelum checkout — tidak increment used_count.
 * Flutter pakai ini untuk preview diskon di layar checkout.
 */
export async function validatePromoCode(req: Request, res: Response) {
  const { code, subtotal, delivery_fee } = req.body as z.infer<typeof validatePromoSchema>;

  const result = await validatePromo(code, subtotal, delivery_fee);

  const finalDeliveryFee = result.delivery_fee_override ?? delivery_fee;
  const total = subtotal + finalDeliveryFee - result.discount;

  return res.json({
    valid: true,
    code: result.promo.code,
    type: result.promo.type,
    discount: result.discount,
    delivery_fee_override: result.delivery_fee_override,
    final_delivery_fee: finalDeliveryFee,
    total,
  });
}
