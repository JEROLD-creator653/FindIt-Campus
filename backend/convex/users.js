import { mutation, query } from "./_generated/server";
import { v } from "convex/values";

export const getByEmail = query({
  args: { email: v.string() },
  handler: async (ctx, args) => {
    return await ctx.db
      .query("users")
      .withIndex("by_email", (q) => q.eq("email", args.email.toLowerCase()))
      .first();
  },
});

export const getByLegacyId = query({
  args: { legacyId: v.string() },
  handler: async (ctx, args) => {
    return await ctx.db
      .query("users")
      .withIndex("by_legacyId", (q) => q.eq("legacyId", args.legacyId))
      .first();
  },
});

export const create = mutation({
  args: {
    legacyId: v.string(),
    name: v.string(),
    email: v.string(),
    phone: v.string(),
    passwordHash: v.string(),
    rating: v.optional(v.number()),
    totalRatings: v.optional(v.number()),
    verificationStatus: v.optional(v.union(v.literal("verified"), v.literal("unverified"))),
    createdAt: v.optional(v.string()),
  },
  handler: async (ctx, args) => {
    const normalizedEmail = args.email.toLowerCase();
    const existing = await ctx.db
      .query("users")
      .withIndex("by_email", (q) => q.eq("email", normalizedEmail))
      .first();

    if (existing) {
      throw new Error("Email already registered");
    }

    await ctx.db.insert("users", {
      legacyId: args.legacyId,
      name: args.name,
      email: normalizedEmail,
      phone: args.phone,
      passwordHash: args.passwordHash,
      rating: args.rating ?? 5,
      totalRatings: args.totalRatings ?? 0,
      verificationStatus: args.verificationStatus ?? "unverified",
      createdAt: args.createdAt ?? new Date().toISOString(),
    });

    return {
      id: args.legacyId,
      name: args.name,
      email: normalizedEmail,
      phone: args.phone,
    };
  },
});

export const updateRatingStats = mutation({
  args: {
    userId: v.string(),
    rating: v.number(),
    totalRatings: v.number(),
  },
  handler: async (ctx, args) => {
    const user = await ctx.db
      .query("users")
      .withIndex("by_legacyId", (q) => q.eq("legacyId", args.userId))
      .first();

    if (!user) {
      return null;
    }

    await ctx.db.patch(user._id, {
      rating: args.rating,
      totalRatings: args.totalRatings,
    });

    return true;
  },
});

export const insertFromMigration = mutation({
  args: {
    legacyId: v.string(),
    name: v.string(),
    email: v.string(),
    phone: v.string(),
    passwordHash: v.string(),
    rating: v.number(),
    totalRatings: v.number(),
    verificationStatus: v.union(v.literal("verified"), v.literal("unverified")),
    createdAt: v.string(),
  },
  handler: async (ctx, args) => {
    const existing = await ctx.db
      .query("users")
      .withIndex("by_legacyId", (q) => q.eq("legacyId", args.legacyId))
      .first();

    if (existing) {
      return false;
    }

    await ctx.db.insert("users", {
      legacyId: args.legacyId,
      name: args.name,
      email: args.email.toLowerCase(),
      phone: args.phone,
      passwordHash: args.passwordHash,
      rating: args.rating,
      totalRatings: args.totalRatings,
      verificationStatus: args.verificationStatus,
      createdAt: args.createdAt,
    });

    return true;
  },
});
