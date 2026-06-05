import { Router } from 'express';
import { authenticate, requireUser } from '../middleware/auth.middleware.js';
import { validate } from '../middleware/validate.middleware.js';
import { asyncHandler } from '../utils/asyncHandler.js';
import { createReview, createReviewSchema } from '../controllers/review.controller.js';

const router = Router();

router.post('/', authenticate, requireUser, validate(createReviewSchema), asyncHandler(createReview));

export default router;
