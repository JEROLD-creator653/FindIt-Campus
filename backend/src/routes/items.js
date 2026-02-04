import express from 'express';
import multer from 'multer';
import { v4 as uuidv4 } from 'uuid';

import jwt from 'jsonwebtoken';
import { query } from '../db.js';
import { authMiddleware } from '../middleware/auth.js';

const router = express.Router();

const upload = multer({ dest: process.env.UPLOAD_DIR || 'uploads' });

router.post('/', authMiddleware, upload.single('image'), async (req, res) => {
  try {
    const { title, description, category, status, location, date } = req.body;
    if (!title || !description || !category || !status || !location || !date) {
      return res.status(400).json({ message: 'Missing required fields' });
    }

    const id = uuidv4();
    const imageUrl = req.file ? `/${req.file.path.replaceAll('\\', '/')}` : '';

    const result = await query(
      `INSERT INTO items (id, title, description, category, status, image_url, location, date, user_id)
       VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9)
       RETURNING *`,
      [id, title, description, category, status, imageUrl, location, date, req.user.id],
    );

    return res.status(201).json(result.rows[0]);
  } catch (error) {
    return res.status(500).json({ message: 'Unable to create item' });
  }
});

router.get('/', async (req, res) => {
  try {
    const {
      status,
      page = 1,
      limit = 10,
      query: searchQuery,
      category,
      location,
      dateFrom,
      dateTo,
      statusFilter,
      mine,
    } = req.query;

    if (mine === 'true') {
      const header = req.headers.authorization;
      if (!header) {
        return res.status(401).json({ message: 'Missing token' });
      }
      try {
        const token = header.replace('Bearer ', '');
        const decoded = jwt.verify(token, process.env.JWT_SECRET);
        req.user = decoded;
      } catch (error) {
        return res.status(401).json({ message: 'Invalid token' });
      }
    }

    const filters = [];
    const values = [];
    let idx = 1;

    if (status) {
      filters.push(`items.status = $${idx++}`);
      values.push(status);
    }

    if (statusFilter) {
      filters.push(`items.status = $${idx++}`);
      values.push(statusFilter);
    }

    if (category) {
      filters.push(`items.category ILIKE $${idx++}`);
      values.push(category);
    }

    if (location) {
      filters.push(`items.location ILIKE $${idx++}`);
      values.push(`%${location}%`);
    }

    if (searchQuery) {
      filters.push(`(items.title ILIKE $${idx++} OR items.description ILIKE $${idx++})`);
      values.push(`%${searchQuery}%`, `%${searchQuery}%`);
    }

    if (dateFrom) {
      filters.push(`items.date >= $${idx++}`);
      values.push(dateFrom);
    }

    if (dateTo) {
      filters.push(`items.date <= $${idx++}`);
      values.push(dateTo);
    }

    if (mine === 'true') {
      filters.push(`items.user_id = $${idx++}`);
      values.push(req.user?.id ?? '');
    }

    const whereClause = filters.length ? `WHERE ${filters.join(' AND ')}` : '';

    const offset = (Number(page) - 1) * Number(limit);

    const result = await query(
      `SELECT items.*, users.name AS user_name, users.email AS user_email, users.phone AS user_phone
       FROM items
       JOIN users ON users.id = items.user_id
       ${whereClause}
       ORDER BY items.created_at DESC
       LIMIT $${idx++} OFFSET $${idx++}`,
      [...values, limit, offset],
    );

    return res.json(result.rows);
  } catch (error) {
    return res.status(500).json({ message: 'Unable to fetch items' });
  }
});

router.get('/:id', async (req, res) => {
  try {
    const result = await query(
      `SELECT items.*, users.name AS user_name, users.email AS user_email, users.phone AS user_phone
       FROM items
       JOIN users ON users.id = items.user_id
       WHERE items.id = $1`,
      [req.params.id],
    );
    if (result.rows.length === 0) {
      return res.status(404).json({ message: 'Item not found' });
    }
    return res.json(result.rows[0]);
  } catch (error) {
    return res.status(500).json({ message: 'Unable to fetch item' });
  }
});

router.put('/:id', authMiddleware, async (req, res) => {
  try {
    const { title, description, category, status, location } = req.body;
    const result = await query(
      `UPDATE items
       SET title = $1, description = $2, category = $3, status = $4, location = $5
       WHERE id = $6 AND user_id = $7
       RETURNING *`,
      [title, description, category, status, location, req.params.id, req.user.id],
    );

    if (result.rows.length === 0) {
      return res.status(404).json({ message: 'Item not found' });
    }
    return res.json(result.rows[0]);
  } catch (error) {
    return res.status(500).json({ message: 'Unable to update item' });
  }
});

router.delete('/:id', authMiddleware, async (req, res) => {
  try {
    const result = await query('DELETE FROM items WHERE id = $1 AND user_id = $2', [req.params.id, req.user.id]);
    if (result.rowCount === 0) {
      return res.status(404).json({ message: 'Item not found' });
    }
    return res.status(204).send();
  } catch (error) {
    return res.status(500).json({ message: 'Unable to delete item' });
  }
});

router.patch('/:id/return', authMiddleware, async (req, res) => {
  try {
    const result = await query(
      `UPDATE items
       SET status = 'RETURNED'
       WHERE id = $1 AND user_id = $2
       RETURNING *`,
      [req.params.id, req.user.id],
    );
    if (result.rows.length === 0) {
      return res.status(404).json({ message: 'Item not found' });
    }
    return res.json(result.rows[0]);
  } catch (error) {
    return res.status(500).json({ message: 'Unable to mark returned' });
  }
});

export default router;
