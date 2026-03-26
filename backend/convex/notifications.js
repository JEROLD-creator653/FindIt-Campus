import { mutation, query } from "./_generated/server";
import { v } from "convex/values";

const toApiNotification = (notification) => ({
  id: notification.legacyId,
  user_id: notification.userId,
  title: notification.title,
  message: notification.message,
  type: notification.type,
  read: notification.read,
  created_at: notification.createdAt,
});

export const listByUser = query({
  args: {
    userId: v.string(),
    unreadOnly: v.optional(v.boolean()),
  },
  handler: async (ctx, args) => {
    let notifications;

    if (args.unreadOnly) {
      notifications = await ctx.db
        .query("notifications")
        .withIndex("by_userId_read", (q) => q.eq("userId", args.userId).eq("read", false))
        .collect();
    } else {
      notifications = await ctx.db
        .query("notifications")
        .withIndex("by_userId", (q) => q.eq("userId", args.userId))
        .collect();
    }

    notifications.sort((a, b) => (a.createdAt < b.createdAt ? 1 : -1));
    return notifications.slice(0, 50).map(toApiNotification);
  },
});

export const unreadCount = query({
  args: {
    userId: v.string(),
  },
  handler: async (ctx, args) => {
    const unread = await ctx.db
      .query("notifications")
      .withIndex("by_userId_read", (q) => q.eq("userId", args.userId).eq("read", false))
      .collect();

    return { unreadCount: unread.length };
  },
});

export const markAsRead = mutation({
  args: {
    notificationId: v.string(),
    userId: v.string(),
  },
  handler: async (ctx, args) => {
    const notification = await ctx.db
      .query("notifications")
      .withIndex("by_legacyId", (q) => q.eq("legacyId", args.notificationId))
      .first();

    if (!notification || notification.userId !== args.userId) {
      return false;
    }

    await ctx.db.patch(notification._id, { read: true });
    return true;
  },
});

export const markAllAsRead = mutation({
  args: {
    userId: v.string(),
  },
  handler: async (ctx, args) => {
    const notifications = await ctx.db
      .query("notifications")
      .withIndex("by_userId_read", (q) => q.eq("userId", args.userId).eq("read", false))
      .collect();

    for (const notification of notifications) {
      await ctx.db.patch(notification._id, { read: true });
    }

    return true;
  },
});

export const deleteByLegacyId = mutation({
  args: {
    notificationId: v.string(),
    userId: v.string(),
  },
  handler: async (ctx, args) => {
    const notification = await ctx.db
      .query("notifications")
      .withIndex("by_legacyId", (q) => q.eq("legacyId", args.notificationId))
      .first();

    if (!notification || notification.userId !== args.userId) {
      return false;
    }

    await ctx.db.delete(notification._id);
    return true;
  },
});

export const createNotification = mutation({
  args: {
    legacyId: v.string(),
    userId: v.string(),
    title: v.string(),
    message: v.string(),
    type: v.optional(v.union(v.literal("message"), v.literal("match"), v.literal("update"), v.literal("info"))),
    createdAt: v.optional(v.string()),
  },
  handler: async (ctx, args) => {
    await ctx.db.insert("notifications", {
      legacyId: args.legacyId,
      userId: args.userId,
      title: args.title,
      message: args.message,
      type: args.type ?? "info",
      read: false,
      createdAt: args.createdAt ?? new Date().toISOString(),
    });

    return args.legacyId;
  },
});

export const insertFromMigration = mutation({
  args: {
    legacyId: v.string(),
    userId: v.string(),
    title: v.string(),
    message: v.string(),
    type: v.union(v.literal("message"), v.literal("match"), v.literal("update"), v.literal("info")),
    read: v.boolean(),
    createdAt: v.string(),
  },
  handler: async (ctx, args) => {
    const existing = await ctx.db
      .query("notifications")
      .withIndex("by_legacyId", (q) => q.eq("legacyId", args.legacyId))
      .first();

    if (existing) {
      return false;
    }

    await ctx.db.insert("notifications", {
      legacyId: args.legacyId,
      userId: args.userId,
      title: args.title,
      message: args.message,
      type: args.type,
      read: args.read,
      createdAt: args.createdAt,
    });

    return true;
  },
});
