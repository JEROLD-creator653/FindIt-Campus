import express from 'express';
import { v4 as uuidv4 } from 'uuid';
import { pool, query } from '../db.js';
import { authMiddleware } from '../middleware/auth.js';

const router = express.Router();

// Get user notifications
router.get('/', authMiddleware, async (req, res) => {
  try {
    const userId = req.userId;
    const { unread_only } = req.query;

    let query = 'SELECT * FROM notifications WHERE user_id = $1';
    const params = [userId];

    if (unread_only === 'true') {
      query += ' AND read = FALSE';
    }

    query += ' ORDER BY created_at DESC LIMIT 50';

    const result = await pool.query(query, params);
    res.json(result.rows);
  } catch (error) {
    console.error('Error fetching notifications:', error);
    res.status(500).json({ error: 'Failed to fetch notifications' });
  }
});

// Get unread notification count
router.get('/unread-count', authMiddleware, async (req, res) => {
  try {
    const userId = req.userId;
    const result = await pool.query(
      'SELECT COUNT(*) as count FROM notifications WHERE user_id = $1 AND read = FALSE',
      [userId]
    );
    res.json({ unreadCount: parseInt(result.rows[0].count) });
  } catch (error) {
    console.error('Error fetching unread count:', error);
    res.status(500).json({ error: 'Failed to fetch unread count' });
  }
});

// Mark notification as read
router.patch('/:notificationId/read', authMiddleware, async (req, res) => {
  try {
    const { notificationId } = req.params;
    await pool.query('UPDATE notifications SET read = TRUE WHERE id = $1', [notificationId]);
    res.json({ message: 'Notification marked as read' });
  } catch (error) {
    console.error('Error marking notification as read:', error);
    res.status(500).json({ error: 'Failed to update notification' });
  }
});

// Mark all notifications as read
router.patch('/mark-all/read', authMiddleware, async (req, res) => {
  try {
    const userId = req.userId;
    await pool.query('UPDATE notifications SET read = TRUE WHERE user_id = $1 AND read = FALSE', [userId]);
    res.json({ message: 'All notifications marked as read' });
  } catch (error) {
    console.error('Error marking all notifications as read:', error);
    res.status(500).json({ error: 'Failed to update notifications' });
  }
});

// Create notification (internal use)
export async function createNotification(userId, title, message, type = 'info', itemId = null) {
  try {
    const notificationId = uuidv4();
    await pool.query(
      `INSERT INTO notifications (id, user_id, title, message, type, read)
       VALUES ($1, $2, $3, $4, $5, FALSE)`,
      [notificationId, userId, title, message, type]
    );
    return notificationId;
  } catch (error) {
    console.error('Error creating notification:', error);
  }
}

// Delete notification
router.delete('/:notificationId', authMiddleware, async (req, res) => {
  try {
    const { notificationId } = req.params;
    await pool.query('DELETE FROM notifications WHERE id = $1', [notificationId]);
    res.json({ message: 'Notification deleted' });
  } catch (error) {
    console.error('Error deleting notification:', error);
    res.status(500).json({ error: 'Failed to delete notification' });
  }
});

export default router;
