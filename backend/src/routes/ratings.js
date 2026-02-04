import express from 'express';
import { v4 as uuidv4 } from 'uuid';
import { pool, query } from '../db.js';
import { authMiddleware } from '../middleware/auth.js';

const router = express.Router();

// Get user's average rating
router.get('/users/:userId/rating', async (req, res) => {
  try {
    const { userId } = req.params;
    const result = await pool.query(
      'SELECT AVG(rating) as avg_rating, COUNT(*) as total_ratings FROM ratings WHERE rated_user_id = $1',
      [userId]
    );
    const data = result.rows[0];
    res.json({
      averageRating: data.avg_rating ? parseFloat(data.avg_rating).toFixed(1) : 0,
      totalRatings: parseInt(data.total_ratings),
    });
  } catch (error) {
    console.error('Error fetching rating:', error);
    res.status(500).json({ error: 'Failed to fetch rating' });
  }
});

// Get item ratings
router.get('/items/:itemId/ratings', async (req, res) => {
  try {
    const { itemId } = req.params;
    const result = await pool.query(
      `SELECT r.*, u.name as rater_name FROM ratings r
       JOIN users u ON r.rater_id = u.id
       WHERE r.item_id = $1 ORDER BY r.created_at DESC`,
      [itemId]
    );
    res.json(result.rows);
  } catch (error) {
    console.error('Error fetching item ratings:', error);
    res.status(500).json({ error: 'Failed to fetch ratings' });
  }
});

// Create rating (requires auth)
router.post('/', authMiddleware, async (req, res) => {
  try {
    const { rated_user_id, item_id, rating, comment } = req.body;
    const rater_id = req.userId;

    if (!rated_user_id || !rating || rating < 1 || rating > 5) {
      return res.status(400).json({ error: 'Invalid rating data' });
    }

    const ratingId = uuidv4();
    await pool.query(
      `INSERT INTO ratings (id, rater_id, rated_user_id, item_id, rating, comment)
       VALUES ($1, $2, $3, $4, $5, $6)`,
      [ratingId, rater_id, rated_user_id, item_id, rating, comment || null]
    );

    // Update user's average rating
    await pool.query(
      `UPDATE users SET 
       rating = (SELECT AVG(rating) FROM ratings WHERE rated_user_id = $1),
       total_ratings = (SELECT COUNT(*) FROM ratings WHERE rated_user_id = $1)
       WHERE id = $1`,
      [rated_user_id]
    );

    res.json({ id: ratingId, message: 'Rating submitted successfully' });
  } catch (error) {
    console.error('Error creating rating:', error);
    res.status(500).json({ error: 'Failed to create rating' });
  }
});

// Get user ratings
router.get('/users/:userId', async (req, res) => {
  try {
    const { userId } = req.params;
    const result = await pool.query(
      `SELECT r.*, u.name as rater_name FROM ratings r
       JOIN users u ON r.rater_id = u.id
       WHERE r.rated_user_id = $1 ORDER BY r.created_at DESC LIMIT 10`,
      [userId]
    );
    res.json(result.rows);
  } catch (error) {
    console.error('Error fetching user ratings:', error);
    res.status(500).json({ error: 'Failed to fetch ratings' });
  }
});

export default router;
