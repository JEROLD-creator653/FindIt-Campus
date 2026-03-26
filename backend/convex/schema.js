import { defineSchema, defineTable } from "convex/server";
import { v } from "convex/values";

export default defineSchema({
  users: defineTable({
    legacyId: v.string(),
    name: v.string(),
    email: v.string(),
    phone: v.string(),
    passwordHash: v.string(),
    rating: v.number(),
    totalRatings: v.number(),
    verificationStatus: v.union(v.literal("verified"), v.literal("unverified")),
    createdAt: v.string(),
  })
    .index("by_legacyId", ["legacyId"])
    .index("by_email", ["email"]),

  items: defineTable({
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
  })
    .index("by_legacyId", ["legacyId"])
    .index("by_userId", ["userId"])
    .index("by_status", ["status"])
    .index("by_category", ["category"])
    .index("by_createdAt", ["createdAt"]),

  messages: defineTable({
    legacyId: v.string(),
    senderId: v.string(),
    receiverId: v.string(),
    itemId: v.string(),
    message: v.string(),
    createdAt: v.string(),
  })
    .index("by_legacyId", ["legacyId"])
    .index("by_itemId", ["itemId"]) 
    .index("by_senderId", ["senderId"])
    .index("by_receiverId", ["receiverId"]),

  ratings: defineTable({
    legacyId: v.string(),
    raterId: v.string(),
    ratedUserId: v.string(),
    itemId: v.optional(v.string()),
    rating: v.number(),
    comment: v.optional(v.string()),
    createdAt: v.string(),
  })
    .index("by_legacyId", ["legacyId"])
    .index("by_ratedUserId", ["ratedUserId"])
    .index("by_itemId", ["itemId"]),

  notifications: defineTable({
    legacyId: v.string(),
    userId: v.string(),
    title: v.string(),
    message: v.string(),
    type: v.union(v.literal("message"), v.literal("match"), v.literal("update"), v.literal("info")),
    read: v.boolean(),
    createdAt: v.string(),
  })
    .index("by_legacyId", ["legacyId"])
    .index("by_userId", ["userId"]) 
    .index("by_userId_read", ["userId", "read"]),
});
