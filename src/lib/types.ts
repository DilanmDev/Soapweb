import { z } from 'zod';

export const ProductSchema = z.object({
	id: z.string().uuid(),
	slug: z.string(),
	name: z.string(),
	description: z.string(),
	price_cop: z.number().int().nonnegative(),
	stock: z.number().int().nonnegative(),
	image_url: z.string().nullable(),
	active: z.boolean(),
});
export type Product = z.infer<typeof ProductSchema>;

export const CartLineSchema = z.object({
	id: z.string().uuid(),
	qty: z.number().int().min(1).max(20),
});
export type CartLine = z.infer<typeof CartLineSchema>;
