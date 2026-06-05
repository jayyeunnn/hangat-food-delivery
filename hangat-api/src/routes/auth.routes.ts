import { Router } from 'express';
import { authenticate, requireUser } from '../middleware/auth.middleware.js';
import { validate } from '../middleware/validate.middleware.js';
import { asyncHandler } from '../utils/asyncHandler.js';
import {
  register,
  registerSchema,
  updateProfile,
  updateProfileSchema,
  verify,
} from '../controllers/auth.controller.js';

const router = Router();

// Semua route auth butuh ID token Firebase yang valid.
router.post('/verify', authenticate, asyncHandler(verify));
router.post('/register', authenticate, validate(registerSchema), asyncHandler(register));
router.put(
  '/profile',
  authenticate,
  requireUser,
  validate(updateProfileSchema),
  asyncHandler(updateProfile),
);

export default router;
