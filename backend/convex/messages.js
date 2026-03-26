import { mutation, query } from "./_generated/server";
import { v } from "convex/values";

const toApiMessage = (message) => ({
  id: message.legacyId,
  sender_id: message.senderId,
  receiver_id: message.receiverId,
  item_id: message.itemId,
  message: message.message,
  created_at: message.createdAt,
});

export const create = mutation({
  args: {
    legacyId: v.string(),
    senderId: v.string(),
    receiverId: v.string(),
    itemId: v.string(),
    message: v.string(),
    createdAt: v.optional(v.string()),
  },
  handler: async (ctx, args) => {
    await ctx.db.insert("messages", {
      legacyId: args.legacyId,
      senderId: args.senderId,
      receiverId: args.receiverId,
      itemId: args.itemId,
      message: args.message,
      createdAt: args.createdAt ?? new Date().toISOString(),
    });

    return {
      id: args.legacyId,
      sender_id: args.senderId,
      receiver_id: args.receiverId,
      item_id: args.itemId,
      message: args.message,
      created_at: args.createdAt ?? new Date().toISOString(),
    };
  },
});

export const listByItem = query({
  args: {
    itemId: v.string(),
  },
  handler: async (ctx, args) => {
    const messages = await ctx.db
      .query("messages")
      .withIndex("by_itemId", (q) => q.eq("itemId", args.itemId))
      .collect();

    messages.sort((a, b) => (a.createdAt > b.createdAt ? 1 : -1));

    return messages.map(toApiMessage);
  },
});

export const insertFromMigration = mutation({
  args: {
    legacyId: v.string(),
    senderId: v.string(),
    receiverId: v.string(),
    itemId: v.string(),
    message: v.string(),
    createdAt: v.string(),
  },
  handler: async (ctx, args) => {
    const existing = await ctx.db
      .query("messages")
      .withIndex("by_legacyId", (q) => q.eq("legacyId", args.legacyId))
      .first();

    if (existing) {
      return false;
    }

    await ctx.db.insert("messages", {
      legacyId: args.legacyId,
      senderId: args.senderId,
      receiverId: args.receiverId,
      itemId: args.itemId,
      message: args.message,
      createdAt: args.createdAt,
    });

    return true;
  },
});
