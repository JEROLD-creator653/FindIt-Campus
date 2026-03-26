import { mutation, query } from "./_generated/server";
import { v } from "convex/values";

const toApiRating = (rating, raterName) => ({
  id: rating.legacyId,
  rater_id: rating.raterId,
  rated_user_id: rating.ratedUserId,
  item_id: rating.itemId ?? null,
  rating: rating.rating,
  comment: rating.comment ?? null,
  created_at: rating.createdAt,
  rater_name: raterName,
});

async function calculateUserStats(ctx, userId) {
  const ratings = await ctx.db
    .query("ratings")
    .withIndex("by_ratedUserId", (q) => q.eq("ratedUserId", userId))
    .collect();

  const totalRatings = ratings.length;
  if (totalRatings === 0) {
    return { averageRating: 0, totalRatings: 0 };
  }

  const sum = ratings.reduce((acc, curr) => acc + curr.rating, 0);
  return {
    averageRating: sum / totalRatings,
    totalRatings,
  };
}

export const getUserRating = query({
  args: { userId: v.string() },
  handler: async (ctx, args) => {
    const stats = await calculateUserStats(ctx, args.userId);
    return {
      averageRating: stats.averageRating ? Number(stats.averageRating).toFixed(1) : 0,
      totalRatings: stats.totalRatings,
    };
  },
});

export const getItemRatings = query({
  args: { itemId: v.string() },
  handler: async (ctx, args) => {
    const ratings = await ctx.db
      .query("ratings")
      .withIndex("by_itemId", (q) => q.eq("itemId", args.itemId))
      .collect();

    ratings.sort((a, b) => (a.createdAt < b.createdAt ? 1 : -1));

    const users = await ctx.db.query("users").collect();
    const names = new Map(users.map((user) => [user.legacyId, user.name]));

    return ratings.map((rating) => toApiRating(rating, names.get(rating.raterId) ?? "Unknown"));
  },
});

export const create = mutation({
  args: {
    legacyId: v.string(),
    raterId: v.string(),
    ratedUserId: v.string(),
    itemId: v.optional(v.string()),
    rating: v.number(),
    comment: v.optional(v.string()),
    createdAt: v.optional(v.string()),
  },
  handler: async (ctx, args) => {
    await ctx.db.insert("ratings", {
      legacyId: args.legacyId,
      raterId: args.raterId,
      ratedUserId: args.ratedUserId,
      itemId: args.itemId,
      rating: args.rating,
      comment: args.comment,
      createdAt: args.createdAt ?? new Date().toISOString(),
    });

    const stats = await calculateUserStats(ctx, args.ratedUserId);
    const user = await ctx.db
      .query("users")
      .withIndex("by_legacyId", (q) => q.eq("legacyId", args.ratedUserId))
      .first();

    if (user) {
      await ctx.db.patch(user._id, {
        rating: stats.averageRating,
        totalRatings: stats.totalRatings,
      });
    }

    return { id: args.legacyId, message: "Rating submitted successfully" };
  },
});

export const getUserRatings = query({
  args: { userId: v.string() },
  handler: async (ctx, args) => {
    const ratings = await ctx.db
      .query("ratings")
      .withIndex("by_ratedUserId", (q) => q.eq("ratedUserId", args.userId))
      .collect();

    ratings.sort((a, b) => (a.createdAt < b.createdAt ? 1 : -1));
    const limited = ratings.slice(0, 10);

    const users = await ctx.db.query("users").collect();
    const names = new Map(users.map((user) => [user.legacyId, user.name]));

    return limited.map((rating) => toApiRating(rating, names.get(rating.raterId) ?? "Unknown"));
  },
});

export const insertFromMigration = mutation({
  args: {
    legacyId: v.string(),
    raterId: v.string(),
    ratedUserId: v.string(),
    itemId: v.optional(v.string()),
    rating: v.number(),
    comment: v.optional(v.string()),
    createdAt: v.string(),
  },
  handler: async (ctx, args) => {
    const existing = await ctx.db
      .query("ratings")
      .withIndex("by_legacyId", (q) => q.eq("legacyId", args.legacyId))
      .first();

    if (existing) {
      return false;
    }

    await ctx.db.insert("ratings", {
      legacyId: args.legacyId,
      raterId: args.raterId,
      ratedUserId: args.ratedUserId,
      itemId: args.itemId,
      rating: args.rating,
      comment: args.comment,
      createdAt: args.createdAt,
    });

    return true;
  },
});
