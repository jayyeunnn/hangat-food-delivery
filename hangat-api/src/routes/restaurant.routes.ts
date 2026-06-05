import { Router } from 'express';
import { authenticate, requireUser } from '../middleware/auth.middleware.js';
import { validate } from '../middleware/validate.middleware.js';
import { requireRole } from '../middleware/role.middleware.js';
import { asyncHandler } from '../utils/asyncHandler.js';
import {
  listRestaurants,
  getRestaurant,
  getRestaurantMenu,
  updateRestaurant,
  updateRestaurantSchema,
  toggleRestaurant,
} from '../controllers/restaurant.controller.js';
import {
  createMenuItem,
  createMenuItemSchema,
  createCategory,
  createCategorySchema,
  deleteCategory,
} from '../controllers/menu.controller.js';
import { listRestaurantOrders } from '../controllers/order.controller.js';
import { listReviews } from '../controllers/review.controller.js';

const router = Router();

// --- Publik (tanpa auth) ---
router.get('/', asyncHandler(listRestaurants));
router.get('/:id', asyncHandler(getRestaurant));
router.get('/:id/menu', asyncHandler(getRestaurantMenu));

// --- Owner only ---
const ownerGuard = [authenticate, requireUser, requireRole('RESTAURANT')];

router.put('/:id', ...ownerGuard, validate(updateRestaurantSchema), asyncHandler(updateRestaurant));
router.patch('/:id/toggle', ...ownerGuard, asyncHandler(toggleRestaurant));
router.post('/:id/menu', ...ownerGuard, validate(createMenuItemSchema), asyncHandler(createMenuItem));
router.post('/:id/categories', ...ownerGuard, validate(createCategorySchema), asyncHandler(createCategory));
router.delete('/:id/categories/:categoryId', ...ownerGuard, asyncHandler(deleteCategory));
router.get('/:id/orders', ...ownerGuard, asyncHandler(listRestaurantOrders));
router.get('/:id/reviews', asyncHandler(listReviews)); // publik

export default router;
