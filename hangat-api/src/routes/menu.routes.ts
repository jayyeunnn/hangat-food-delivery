import { Router } from 'express';
import { authenticate, requireUser } from '../middleware/auth.middleware.js';
import { validate } from '../middleware/validate.middleware.js';
import { requireRole } from '../middleware/role.middleware.js';
import { asyncHandler } from '../utils/asyncHandler.js';
import {
  updateMenuItem,
  updateMenuItemSchema,
  deleteMenuItem,
  toggleMenuItem,
} from '../controllers/menu.controller.js';

const router = Router();

const ownerGuard = [authenticate, requireUser, requireRole('RESTAURANT')];

router.put('/:itemId', ...ownerGuard, validate(updateMenuItemSchema), asyncHandler(updateMenuItem));
router.delete('/:itemId', ...ownerGuard, asyncHandler(deleteMenuItem));
router.patch('/:itemId/toggle', ...ownerGuard, asyncHandler(toggleMenuItem));

export default router;
