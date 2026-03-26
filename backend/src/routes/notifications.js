import express from 'express';
import { v4 as uuidv4 } from 'uuid';
import { convexMutation, convexQuery } from '../convexClient.js';
import { authMiddleware } from '../middleware/auth.js';

const router = express.Router();

// Get user notifications
router.get('/', authMiddleware, async (req, res) => {
  try {
    const userId = req.user.id;
    const { unread_only } = req.query;

    const notifications = await convexQuery('notifications:listByUser', {
      userId,
      unreadOnly: unread_only === 'true',
    });

    res.json(notifications);
  } catch (error) {
    console.error('Error fetching notifications:', error);
    res.status(500).json({ error: 'Failed to fetch notifications' });
  }
});

// Get unread notification count
router.get('/unread-count', authMiddleware, async (req, res) => {
  try {
    const userId = req.user.id;
    const result = await convexQuery('notifications:unreadCount', { userId });
    res.json(result);
  } catch (error) {
    console.error('Error fetching unread count:', error);
    res.status(500).json({ error: 'Failed to fetch unread count' });
  }
});

// Mark notification as read
router.patch('/:notificationId/read', authMiddleware, async (req, res) => {
  try {
    const { notificationId } = req.params;
    await convexMutation('notifications:markAsRead', {
      notificationId,
      userId: req.user.id,
    });
    res.json({ message: 'Notification marked as read' });
  } catch (error) {
    console.error('Error marking notification as read:', error);
    res.status(500).json({ error: 'Failed to update notification' });
  }
});

// Mark all notifications as read
router.patch('/mark-all/read', authMiddleware, async (req, res) => {
  try {
    const userId = req.user.id;
    await convexMutation('notifications:markAllAsRead', { userId });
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
    await convexMutation('notifications:createNotification', {
      legacyId: notificationId,
      userId,
      title,
      message,
      type,
    });
    return notificationId;
  } catch (error) {
    console.error('Error creating notification:', error);
  }
}

// Delete notification
router.delete('/:notificationId', authMiddleware, async (req, res) => {
  try {
    const { notificationId } = req.params;
    await convexMutation('notifications:deleteByLegacyId', {
      notificationId,
      userId: req.user.id,
    });
    res.json({ message: 'Notification deleted' });
  } catch (error) {
    console.error('Error deleting notification:', error);
    res.status(500).json({ error: 'Failed to delete notification' });
  }
});

export default router;
