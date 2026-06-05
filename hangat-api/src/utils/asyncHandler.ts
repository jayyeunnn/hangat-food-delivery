import type { NextFunction, Request, Response, RequestHandler } from 'express';

/**
 * Membungkus async route handler agar error otomatis diteruskan
 * ke error middleware via next(err) — tanpa try/catch berulang.
 */
export const asyncHandler =
  (fn: (req: Request, res: Response, next: NextFunction) => Promise<unknown>): RequestHandler =>
  (req, res, next) => {
    Promise.resolve(fn(req, res, next)).catch(next);
  };
