import { Router } from 'express';
import { validate } from '../middleware/validate.middleware.js';
import { asyncHandler } from '../utils/asyncHandler.js';
import { validatePromoCode, validatePromoSchema } from '../controllers/promo.controller.js';

const router = Router();

// Publik — tidak butuh auth (Flutter perlu preview diskon sebelum user login penuh)
router.post('/validate', validate(validatePromoSchema), asyncHandler(validatePromoCode));

export default router;
