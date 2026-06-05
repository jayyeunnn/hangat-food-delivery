import type { NextFunction, Request, Response } from 'express';
import type { ZodSchema } from 'zod';

/**
 * validate — validasi & sanitasi req.body memakai schema Zod.
 * Hasil parse menggantikan req.body (strip field tak dikenal bila
 * schema .strict()/.strip()). ZodError ditangani errorHandler → 400.
 */
export const validate =
  (schema: ZodSchema) => (req: Request, _res: Response, next: NextFunction) => {
    req.body = schema.parse(req.body);
    next();
  };
