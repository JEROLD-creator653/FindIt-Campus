# FindIt Campus

A production-ready lost-and-found mobile application for campus communities. Built with Flutter (frontend) and Node.js/Express (backend) with Convex database, featuring polished UI, smooth animations, dark/light themes, and comprehensive features for posting, browsing, searching, chatting, and managing lost and found items.

## 🌟 Features

- **Authentication**: Secure registration and login with JWT tokens
- **Item Management**: Post, browse, edit, and mark items as lost/found/returned
- **Advanced Search**: Filter by category, location, date range, and keywords
- **Real-time Chat**: Message other users about items
- **Rating System**: Rate users based on interactions
- **Notifications**: Stay updated on item matches and messages
- **Dark/Light Mode**: Toggle between themes with smooth transitions
- **Animations**: Production-level UI with shimmer loading, page transitions, and staggered lists
- **Social Sharing**: Share items via WhatsApp, email, or copy link
- **Campus Statistics**: View dashboard with lost/found/matched items and active users
- **Profile Management**: View stats, edit profile, manage settings

## 🏗️ Folder Structure

```
findit_campus/
├── backend/                    # Node.js/Express backend
│   ├── sql/
│   │   └── schema.sql         # PostgreSQL database schema
│   ├── src/
│   │   ├── routes/            # API routes (auth, items, ratings, notifications, chat)
│   │   ├── middleware/        # Auth middleware
│   │   ├── db.js             # Database connection
│   │   └── server.js         # Express server entry point
│   ├── package.json
│   └── .env                   # Environment variables (create this)
├── lib/                       # Flutter frontend
│   ├── auth/                  # Authentication screens & logic
│   ├── chat/                  # Chat functionality
│   ├── core/                  # Themes, animations, widgets, config
│   ├── items/                 # Item listing, details, post screens
│   ├── models/                # Data models (Item, User, Message)
│   ├── notifications/         # Notification management
│   ├── profile/               # User profile screens
│   ├── ratings/               # Rating widgets & repository
│   ├── services/              # API client, secure storage
│   └── main.dart             # App entry point
├── android/                   # Android-specific files
├── ios/                       # iOS-specific files
├── web/                       # Web-specific files
├── pubspec.yaml              # Flutter dependencies
└── README.md                 # This file
```

## 🛠️ Tech Stack

**Frontend:**
- Flutter 3.10+ (Dart)
- Riverpod (State management)
- Dio (HTTP client)
- flutter_secure_storage (Token storage)
- image_picker (Image uploads)

**Backend:**
- Node.js 18+
- Express.js
- Convex
- JWT (Authentication)
- bcrypt (Password hashing)
- Multer (File uploads)

## 📦 Installation & Setup

### Prerequisites

- Flutter SDK (3.10.8 or higher) - [Install Flutter](https://flutter.dev/docs/get-started/install)
- Node.js (18+ recommended) - [Install Node.js](https://nodejs.org/)
- Convex account/project - [Get started](https://www.convex.dev/)
- (Optional, only for one-time migration) PostgreSQL (14+ recommended) - [Install PostgreSQL](https://www.postgresql.org/download/)
- Git

### Backend Setup

1. **Navigate to backend directory:**
   ```bash
   cd backend
   ```

2. **Install dependencies:**
   ```bash
   npm install
   ```

3. **Initialize Convex and deploy functions/schema:**
   ```bash
   npx convex dev
   ```
   Keep this running once to generate Convex server artifacts and create your deployment.

4. **Create `.env` file in backend directory:**
   ```env
   CONVEX_URL=https://your-deployment.convex.cloud
   # Needed only if you are migrating existing data from PostgreSQL:
   DATABASE_URL=postgresql://postgres:your_password@localhost:5432/findit_campus
   JWT_SECRET=your_super_secret_jwt_key_change_this_in_production
   PORT=4000
   ```

5. **Start the backend server:**
   ```bash
   node src/server.js
   ```
   Server should start at `http://localhost:4000`

6. **(Optional) Migrate existing PostgreSQL data into Convex:**
   ```bash
   npm run migrate:postgres-to-convex
   ```
   This script copies users, items, messages, ratings, and notifications using legacy UUID IDs.

### Frontend Setup

1. **Navigate to project root:**
   ```bash
   cd ..
   ```

2. **Install Flutter dependencies:**
   ```bash
   flutter pub get
   ```

3. **Run the app:**

   **For Web (Chrome):**
   ```bash
   flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:4000 --web-browser-flag "--disable-web-security"
   ```

   **For Android (device/emulator):**
   ```bash
   flutter run -d android --dart-define=API_BASE_URL=http://YOUR_LOCAL_IP:4000
   ```
   Replace `YOUR_LOCAL_IP` with your machine's local IP (e.g., `192.168.1.100`)

   **For iOS (simulator/device):**
   ```bash
   flutter run -d ios --dart-define=API_BASE_URL=http://YOUR_LOCAL_IP:4000
   ```

   **For Windows:**
   ```bash
   flutter run -d windows --dart-define=API_BASE_URL=http://localhost:4000
   ```

4. **Build APK for Android:**
   ```bash
   flutter build apk --release --dart-define=API_BASE_URL=http://YOUR_SERVER_IP:4000
   ```
   APK will be at `build/app/outputs/flutter-apk/app-release.apk`

## 🔑 Demo Credentials

You can register a new account through the app, or use these demo credentials if available:

**Email:** `demo@campus.edu`  
**Password:** `demo123`

**Note:** If demo account doesn't exist, simply register with any email (no verification required for development).

## 🚀 Quick Start Guide

1. **Start Backend Server:**
   ```bash
   cd backend
   node src/server.js
   ```

2. **In a new terminal, start Flutter app:**
   ```bash
   flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:4000 --web-browser-flag "--disable-web-security"
   ```

3. **Register a new account** or use demo credentials

4. **Explore features:**
   - Browse lost/found items in tabs
   - Post a new item using the FAB button
   - Search with filters
   - View item details with hero animations
   - Toggle dark/light mode
   - Check your profile stats

## 📱 Screenshots & Features

### Dashboard
- Welcome greeting with user's first name
- Quick action cards for browsing and posting
- Campus statistics (lost items, found items, matched, active users)
- Animated item cards with hero images
- Pull-to-refresh and infinite scroll

### Item Details
- Full-screen hero image with gradient overlay
- Glass-morphism design cards
- Floating status badges
- Share via WhatsApp/Email/Link
- User ratings display
- Contact owner button
- Mark as returned (owner only)

### Profile
- Gradient header with avatar
- Stats cards: Posts count, Returned items, User rating
- Settings options: Edit profile, Notifications, Privacy, Language, Help, About
- Logout with confirmation

### Animations
- Shimmer loading effects
- Page slide transitions
- Fade and scale effects
- Staggered list animations
- Smooth theme transitions

## 🔧 Configuration

### Change API URL

Update `API_BASE_URL` in the run/build commands:

```bash
flutter run -d chrome --dart-define=API_BASE_URL=http://your-server-url:4000
```

### Database Configuration

Edit `backend/.env`:
```env
CONVEX_URL=https://your-deployment.convex.cloud
# Optional for one-time migration only
DATABASE_URL=postgresql://username:password@host:port/database
```

### File Upload Path

Images are stored in `backend/uploads/` directory (auto-created on first upload).

## 🐛 Troubleshooting

**Backend not starting:**
- Check PostgreSQL is running: `pg_isready`
- Verify database exists: `psql -U postgres -l`
- Check `.env` file configuration

**Flutter app can't connect:**
- Ensure backend is running on port 4000
- For mobile devices, use local IP not `localhost`
- Check firewall settings allow port 4000
- For web, use `--web-browser-flag "--disable-web-security"`

**Hot reload errors:**
- Run `flutter clean && flutter pub get`
- Restart the app completely
- Check for syntax errors: `flutter analyze`

## 📄 License

This project is for educational purposes. Feel free to use and modify as needed.

## 🤝 Contributing

Contributions are welcome! Feel free to submit issues or pull requests.

## 📧 Support

For questions or issues, please create an issue in the repository.

---

**Built with ❤️ using Flutter & Node.js**
