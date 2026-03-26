import express from 'express';
import { v4 as uuidv4 } from 'uuid';

import { convexMutation, convexQuery } from '../convexClient.js';
import { authMiddleware } from '../middleware/auth.js';

const router = express.Router();

router.post('/', authMiddleware, async (req, res) => {
  try {
    const { receiverId, itemId, message } = req.body;
    if (!receiverId || !itemId || !message) {
      return res.status(400).json({ message: 'Missing fields' });
    }

    const id = uuidv4();
    const created = await convexMutation('messages:create', {
      legacyId: id,
      senderId: req.user.id,
      receiverId,
      itemId,
      message,
    });

    return res.status(201).json(created);
  } catch (error) {
    return res.status(500).json({ message: 'Unable to send message' });
  }
});

router.get('/:itemId', authMiddleware, async (req, res) => {
  try {
    const messages = await convexQuery('messages:listByItem', { itemId: req.params.itemId });
    return res.json(messages);
  } catch (error) {
    return res.status(500).json({ message: 'Unable to fetch messages' });
  }
});

export default router;
