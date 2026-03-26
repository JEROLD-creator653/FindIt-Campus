import { mutation, query } from "./_generated/server";
import { v } from "convex/values";

const toApiItem = (item, user) => ({
  id: item.legacyId,
  title: item.title,
  description: item.description,
  category: item.category,
  status: item.status,
  image_url: item.imageUrl,
  location: item.location,
  date: item.date,
  user_id: item.userId,
  rating: item.rating,
  total_ratings: item.totalRatings,
  is_verified: item.isVerified,
  created_at: item.createdAt,
  user_name: user?.name ?? null,
  user_email: user?.email ?? null,
  user_phone: user?.phone ?? null,
});

const includesCI = (value, search) => value.toLowerCase().includes(search.toLowerCase());

export const create = mutation({
  args: {
    legacyId: v.string(),
    title: v.string(),
    description: v.string(),
    category: v.string(),
    status: v.union(v.literal("LOST"), v.literal("FOUND"), v.literal("RETURNED")),
    imageUrl: v.string(),
    location: v.string(),
    date: v.string(),
    userId: v.string(),
    createdAt: v.optional(v.string()),
  },
  handler: async (ctx, args) => {
    await ctx.db.insert("items", {
      legacyId: args.legacyId,
      title: args.title,
      description: args.description,
      category: args.category,
      status: args.status,
      imageUrl: args.imageUrl,
      location: args.location,
      date: args.date,
      userId: args.userId,
      rating: 0,
      totalRatings: 0,
      isVerified: false,
      createdAt: args.createdAt ?? new Date().toISOString(),
    });

    return await getByLegacyIdImpl(ctx, args.legacyId);
  },
});

export const list = query({
  args: {
    status: v.optional(v.string()),
    page: v.optional(v.number()),
    limit: v.optional(v.number()),
    searchQuery: v.optional(v.string()),
    category: v.optional(v.string()),
    location: v.optional(v.string()),
    dateFrom: v.optional(v.string()),
    dateTo: v.optional(v.string()),
    statusFilter: v.optional(v.string()),
    mine: v.optional(v.boolean()),
    currentUserId: v.optional(v.string()),
  },
  handler: async (ctx, args) => {
    let items = await ctx.db.query("items").withIndex("by_createdAt").collect();

    if (args.status) {
      items = items.filter((item) => item.status === args.status);
    }

    if (args.statusFilter) {
      items = items.filter((item) => item.status === args.statusFilter);
    }

    if (args.category) {
      items = items.filter((item) => includesCI(item.category, args.category));
    }

    if (args.location) {
      items = items.filter((item) => includesCI(item.location, args.location));
    }

    if (args.searchQuery) {
      items = items.filter(
        (item) => includesCI(item.title, args.searchQuery) || includesCI(item.description, args.searchQuery),
      );
    }

    if (args.dateFrom) {
      items = items.filter((item) => item.date >= args.dateFrom);
    }

    if (args.dateTo) {
      items = items.filter((item) => item.date <= args.dateTo);
    }

    if (args.mine && args.currentUserId) {
      items = items.filter((item) => item.userId === args.currentUserId);
    }

    items.sort((a, b) => (a.createdAt < b.createdAt ? 1 : -1));

    const page = args.page ?? 1;
    const limit = args.limit ?? 10;
    const offset = (page - 1) * limit;
    const pagedItems = items.slice(offset, offset + limit);

    const users = await ctx.db.query("users").collect();
    const userByLegacyId = new Map(users.map((user) => [user.legacyId, user]));

    return pagedItems.map((item) => toApiItem(item, userByLegacyId.get(item.userId)));
  },
});

export const getByLegacyId = query({
  args: { legacyId: v.string() },
  handler: async (ctx, args) => {
    return await getByLegacyIdImpl(ctx, args.legacyId);
  },
});

export const updateByLegacyId = mutation({
  args: {
    legacyId: v.string(),
    userId: v.string(),
    title: v.string(),
    description: v.string(),
    category: v.string(),
    status: v.union(v.literal("LOST"), v.literal("FOUND"), v.literal("RETURNED")),
    location: v.string(),
  },
  handler: async (ctx, args) => {
    const item = await ctx.db
      .query("items")
      .withIndex("by_legacyId", (q) => q.eq("legacyId", args.legacyId))
      .first();

    if (!item || item.userId !== args.userId) {
      return null;
    }

    await ctx.db.patch(item._id, {
      title: args.title,
      description: args.description,
      category: args.category,
      status: args.status,
      location: args.location,
    });

    return await getByLegacyIdImpl(ctx, args.legacyId);
  },
});

export const deleteByLegacyId = mutation({
  args: {
    legacyId: v.string(),
    userId: v.string(),
  },
  handler: async (ctx, args) => {
    const item = await ctx.db
      .query("items")
      .withIndex("by_legacyId", (q) => q.eq("legacyId", args.legacyId))
      .first();

    if (!item || item.userId !== args.userId) {
      return false;
    }

    await ctx.db.delete(item._id);
    return true;
  },
});

export const markReturned = mutation({
  args: {
    legacyId: v.string(),
    userId: v.string(),
  },
  handler: async (ctx, args) => {
    const item = await ctx.db
      .query("items")
      .withIndex("by_legacyId", (q) => q.eq("legacyId", args.legacyId))
      .first();

    if (!item || item.userId !== args.userId) {
      return null;
    }

    await ctx.db.patch(item._id, { status: "RETURNED" });

    return await getByLegacyIdImpl(ctx, args.legacyId);
  },
});

export const insertFromMigration = mutation({
  args: {
    legacyId: v.string(),
    title: v.string(),
    description: v.string(),
    category: v.string(),
    status: v.union(v.literal("LOST"), v.literal("FOUND"), v.literal("RETURNED")),
    imageUrl: v.string(),
    location: v.string(),
    date: v.string(),
    userId: v.string(),
    rating: v.number(),
    totalRatings: v.number(),
    isVerified: v.boolean(),
    createdAt: v.string(),
  },
  handler: async (ctx, args) => {
    const existing = await ctx.db
      .query("items")
      .withIndex("by_legacyId", (q) => q.eq("legacyId", args.legacyId))
      .first();

    if (existing) {
      return false;
    }

    await ctx.db.insert("items", {
      legacyId: args.legacyId,
      title: args.title,
      description: args.description,
      category: args.category,
      status: args.status,
      imageUrl: args.imageUrl,
      location: args.location,
      date: args.date,
      userId: args.userId,
      rating: args.rating,
      totalRatings: args.totalRatings,
      isVerified: args.isVerified,
      createdAt: args.createdAt,
    });

    return true;
  },
});

async function getByLegacyIdImpl(ctx, legacyId) {
  const item = await ctx.db
    .query("items")
    .withIndex("by_legacyId", (q) => q.eq("legacyId", legacyId))
    .first();

  if (!item) {
    return null;
  }

  const user = await ctx.db
    .query("users")
    .withIndex("by_legacyId", (q) => q.eq("legacyId", item.userId))
    .first();

  return toApiItem(item, user);
}
