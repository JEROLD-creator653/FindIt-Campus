import express from 'express';
import cors from 'cors';
import dotenv from 'dotenv';
import path from 'path';
import { fileURLToPath } from 'url';

import authRoutes from './routes/auth.js';
import itemsRoutes from './routes/items.js';
import messagesRoutes from './routes/messages.js';
import ratingsRoutes from './routes/ratings.js';
import notificationsRoutes from './routes/notifications.js';

dotenv.config();

const app = express();
const port = process.env.PORT || 4000;
const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);

app.use(cors({
  origin: '*',
  credentials: true,
  methods: ['GET', 'POST', 'PUT', 'PATCH', 'DELETE', 'OPTIONS'],
  allowedHeaders: ['Content-Type', 'Authorization']
}));
app.use(express.json());

const uploadDir = process.env.UPLOAD_DIR || 'uploads';
const legacyUploadPath = path.join(__dirname, '..', 'uploads');
const configuredUploadPath = path.join(__dirname, '..', uploadDir);

app.use('/uploads', express.static(legacyUploadPath));
if (configuredUploadPath !== legacyUploadPath) {
  app.use('/uploads', express.static(configuredUploadPath));
}
if (process.env.VERCEL) {
  app.use('/uploads', express.static('/tmp/uploads'));
}

app.get('/health', (req, res) => {
  res.json({ status: 'ok' });
});

app.use('/auth', authRoutes);
app.use('/items', itemsRoutes);
app.use('/messages', messagesRoutes);
app.use('/ratings', ratingsRoutes);
app.use('/notifications', notificationsRoutes);

app.use((err, req, res, next) => {
  // eslint-disable-next-line no-console
  console.error(err);
  res.status(500).json({ message: 'Unexpected server error' });
});

if (!process.env.VERCEL) {
  app.listen(port, () => {
    // eslint-disable-next-line no-console
    console.log(`Server running on port ${port}`);
  });
}

export default app;
