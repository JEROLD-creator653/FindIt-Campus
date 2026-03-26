import express from 'express';
import { v4 as uuidv4 } from 'uuid';
import { convexMutation, convexQuery } from '../convexClient.js';
import { authMiddleware } from '../middleware/auth.js';

const router = express.Router();

// Get user's average rating
router.get('/users/:userId/rating', async (req, res) => {
  try {
    const { userId } = req.params;
    const data = await convexQuery('ratings:getUserRating', { userId });
    res.json(data);
  } catch (error) {
    console.error('Error fetching rating:', error);
    res.status(500).json({ error: 'Failed to fetch rating' });
  }
});

// Get item ratings
router.get('/items/:itemId/ratings', async (req, res) => {
  try {
    const { itemId } = req.params;
    const ratings = await convexQuery('ratings:getItemRatings', { itemId });
    res.json(ratings);
  } catch (error) {
    console.error('Error fetching item ratings:', error);
    res.status(500).json({ error: 'Failed to fetch ratings' });
  }
});

// Create rating (requires auth)
router.post('/', authMiddleware, async (req, res) => {
  try {
    const { rated_user_id, item_id, rating, comment } = req.body;
    const rater_id = req.user.id;

    if (!rated_user_id || !rating || rating < 1 || rating > 5) {
      return res.status(400).json({ error: 'Invalid rating data' });
    }

    const ratingId = uuidv4();
    const created = await convexMutation('ratings:create', {
      legacyId: ratingId,
      raterId: rater_id,
      ratedUserId: rated_user_id,
      itemId: item_id || undefined,
      rating,
      comment: comment || undefined,
    });

    res.json(created);
  } catch (error) {
    console.error('Error creating rating:', error);
    res.status(500).json({ error: 'Failed to create rating' });
  }
});

// Get user ratings
router.get('/users/:userId', async (req, res) => {
  try {
    const { userId } = req.params;
    const ratings = await convexQuery('ratings:getUserRatings', { userId });
    res.json(ratings);
  } catch (error) {
    console.error('Error fetching user ratings:', error);
    res.status(500).json({ error: 'Failed to fetch ratings' });
  }
});

export default router;
