import express from 'express';
import multer from 'multer';
import { v4 as uuidv4 } from 'uuid';

import jwt from 'jsonwebtoken';
import { convexMutation, convexQuery } from '../convexClient.js';
import { authMiddleware } from '../middleware/auth.js';

const router = express.Router();

const uploadDir = process.env.VERCEL ? '/tmp/uploads' : (process.env.UPLOAD_DIR || 'uploads');
const upload = multer({ dest: uploadDir });

router.post('/', authMiddleware, upload.single('image'), async (req, res) => {
  try {
    const { title, description, category, status, location, date } = req.body;
    if (!title || !description || !category || !status || !location || !date) {
      return res.status(400).json({ message: 'Missing required fields' });
    }

    const id = uuidv4();
    const imageUrl = req.file ? `/${req.file.path.replaceAll('\\', '/')}` : '';

    const created = await convexMutation('items:create', {
      legacyId: id,
      title,
      description,
      category,
      status,
      imageUrl,
      location,
      date,
      userId: req.user.id,
    });

    return res.status(201).json(created);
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

    const items = await convexQuery('items:list', {
      status,
      page: Number(page),
      limit: Number(limit),
      searchQuery,
      category,
      location,
      dateFrom,
      dateTo,
      statusFilter,
      mine: mine === 'true',
      currentUserId: req.user?.id,
    });

    return res.json(items);
  } catch (error) {
    return res.status(500).json({ message: 'Unable to fetch items' });
  }
});

router.get('/:id', async (req, res) => {
  try {
    const item = await convexQuery('items:getByLegacyId', { legacyId: req.params.id });
    if (!item) {
      return res.status(404).json({ message: 'Item not found' });
    }
    return res.json(item);
  } catch (error) {
    return res.status(500).json({ message: 'Unable to fetch item' });
  }
});

router.put('/:id', authMiddleware, async (req, res) => {
  try {
    const { title, description, category, status, location } = req.body;
    const updated = await convexMutation('items:updateByLegacyId', {
      legacyId: req.params.id,
      userId: req.user.id,
      title,
      description,
      category,
      status,
      location,
    });

    if (!updated) {
      return res.status(404).json({ message: 'Item not found' });
    }
    return res.json(updated);
  } catch (error) {
    return res.status(500).json({ message: 'Unable to update item' });
  }
});

router.delete('/:id', authMiddleware, async (req, res) => {
  try {
    const deleted = await convexMutation('items:deleteByLegacyId', {
      legacyId: req.params.id,
      userId: req.user.id,
    });
    if (!deleted) {
      return res.status(404).json({ message: 'Item not found' });
    }
    return res.status(204).send();
  } catch (error) {
    return res.status(500).json({ message: 'Unable to delete item' });
  }
});

router.patch('/:id/return', authMiddleware, async (req, res) => {
  try {
    const updated = await convexMutation('items:markReturned', {
      legacyId: req.params.id,
      userId: req.user.id,
    });
    if (!updated) {
      return res.status(404).json({ message: 'Item not found' });
    }
    return res.json(updated);
  } catch (error) {
    return res.status(500).json({ message: 'Unable to mark returned' });
  }
});

export default router;
