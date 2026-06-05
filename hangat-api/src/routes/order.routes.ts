import { Router } from 'express';
import { authenticate, requireUser } from '../middleware/auth.middleware.js';
import { validate } from '../middleware/validate.middleware.js';
import { asyncHandler } from '../utils/asyncHandler.js';
import {
  createOrder,
  createOrderSchema,
  listOrders,
  getOrder,
  updateOrderStatus,
  updateStatusSchema,
  cancelOrder,
} from '../controllers/order.controller.js';

const router = Router();

const guard = [authenticate, requireUser];

router.post('/', ...guard, validate(createOrderSchema), asyncHandler(createOrder));
router.get('/', ...guard, asyncHandler(listOrders));
router.get('/:id', ...guard, asyncHandler(getOrder));
router.patch('/:id/status', ...guard, validate(updateStatusSchema), asyncHandler(updateOrderStatus));
router.post('/:id/cancel', ...guard, asyncHandler(cancelOrder));

export default router;
