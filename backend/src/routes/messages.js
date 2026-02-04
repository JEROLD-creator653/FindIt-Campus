import express from 'express';
import { v4 as uuidv4 } from 'uuid';

import { query } from '../db.js';
import { authMiddleware } from '../middleware/auth.js';

const router = express.Router();

router.post('/', authMiddleware, async (req, res) => {
  try {
    const { receiverId, itemId, message } = req.body;
    if (!receiverId || !itemId || !message) {
      return res.status(400).json({ message: 'Missing fields' });
    }

    const id = uuidv4();
    const result = await query(
      `INSERT INTO messages (id, sender_id, receiver_id, item_id, message)
       VALUES ($1, $2, $3, $4, $5)
       RETURNING *`,
      [id, req.user.id, receiverId, itemId, message],
    );

    return res.status(201).json(result.rows[0]);
  } catch (error) {
    return res.status(500).json({ message: 'Unable to send message' });
  }
});

router.get('/:itemId', authMiddleware, async (req, res) => {
  try {
    const result = await query(
      `SELECT * FROM messages
       WHERE item_id = $1
       ORDER BY created_at ASC`,
      [req.params.itemId],
    );
    return res.json(result.rows);
  } catch (error) {
    return res.status(500).json({ message: 'Unable to fetch messages' });
  }
});

export default router;
