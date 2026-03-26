import dotenv from 'dotenv';
import pg from 'pg';
import { ConvexHttpClient } from 'convex/browser';

dotenv.config();

if (!process.env.DATABASE_URL) {
  throw new Error('DATABASE_URL is required for migration');
}

if (!process.env.CONVEX_URL) {
  throw new Error('CONVEX_URL is required for migration');
}

const { Pool } = pg;
const pool = new Pool({ connectionString: process.env.DATABASE_URL });
const convex = new ConvexHttpClient(process.env.CONVEX_URL);

const toIso = (value) => {
  if (!value) {
    return new Date().toISOString();
  }
  return new Date(value).toISOString();
};

async function fetchRows(tableName) {
  try {
    const { rows } = await pool.query(`SELECT * FROM ${tableName} ORDER BY created_at ASC`);
    return rows;
  } catch (error) {
    if (error.code === '42P01') {
      console.log(`Skipping ${tableName}: table does not exist in PostgreSQL source.`);
      return [];
    }
    throw error;
  }
}

async function migrateUsers() {
  const rows = await fetchRows('users');

  for (const row of rows) {
    await convex.mutation('users:insertFromMigration', {
      legacyId: row.id,
      name: row.name,
      email: row.email,
      phone: row.phone ?? '',
      passwordHash: row.password_hash,
      rating: Number(row.rating ?? 5),
      totalRatings: Number(row.total_ratings ?? 0),
      verificationStatus: row.verification_status ?? 'unverified',
      createdAt: toIso(row.created_at),
    });
  }

  return rows.length;
}

async function migrateItems() {
  const rows = await fetchRows('items');

  for (const row of rows) {
    await convex.mutation('items:insertFromMigration', {
      legacyId: row.id,
      title: row.title,
      description: row.description,
      category: row.category,
      status: row.status,
      imageUrl: row.image_url ?? '',
      location: row.location,
      date: toIso(row.date),
      userId: row.user_id,
      rating: Number(row.rating ?? 0),
      totalRatings: Number(row.total_ratings ?? 0),
      isVerified: Boolean(row.is_verified),
      createdAt: toIso(row.created_at),
    });
  }

  return rows.length;
}

async function migrateMessages() {
  const rows = await fetchRows('messages');

  for (const row of rows) {
    await convex.mutation('messages:insertFromMigration', {
      legacyId: row.id,
      senderId: row.sender_id,
      receiverId: row.receiver_id,
      itemId: row.item_id,
      message: row.message,
      createdAt: toIso(row.created_at),
    });
  }

  return rows.length;
}

async function migrateRatings() {
  const rows = await fetchRows('ratings');

  for (const row of rows) {
    if (!row.rater_id || !row.rated_user_id || row.rating == null) {
      continue;
    }
    await convex.mutation('ratings:insertFromMigration', {
      legacyId: row.id,
      raterId: row.rater_id,
      ratedUserId: row.rated_user_id,
      itemId: row.item_id ?? undefined,
      rating: Number(row.rating),
      comment: row.comment ?? undefined,
      createdAt: toIso(row.created_at),
    });
  }

  return rows.length;
}

async function migrateNotifications() {
  const rows = await fetchRows('notifications');

  for (const row of rows) {
    if (!row.user_id || !row.title || !row.message) {
      continue;
    }
    await convex.mutation('notifications:insertFromMigration', {
      legacyId: row.id,
      userId: row.user_id,
      title: row.title,
      message: row.message,
      type: row.type ?? 'info',
      read: Boolean(row.read),
      createdAt: toIso(row.created_at),
    });
  }

  return rows.length;
}

async function main() {
  try {
    console.log('Starting migration from PostgreSQL to Convex...');

    const users = await migrateUsers();
    const items = await migrateItems();
    const messages = await migrateMessages();
    const ratings = await migrateRatings();
    const notifications = await migrateNotifications();

    console.log('Migration completed successfully.');
    console.log({ users, items, messages, ratings, notifications });
  } finally {
    await pool.end();
  }
}

main().catch((error) => {
  console.error('Migration failed:', error);
  process.exit(1);
});
