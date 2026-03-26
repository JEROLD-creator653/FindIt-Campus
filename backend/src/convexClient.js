import dotenv from 'dotenv';
import { ConvexHttpClient } from 'convex/browser';

dotenv.config();

if (!process.env.CONVEX_URL) {
  throw new Error('CONVEX_URL is required in backend/.env');
}

const convex = new ConvexHttpClient(process.env.CONVEX_URL);

export const convexQuery = async (name, args = {}) => convex.query(name, args);
export const convexMutation = async (name, args = {}) => convex.mutation(name, args);
