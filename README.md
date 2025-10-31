# StreamSync Lite - Mobile Learning App

A mobile learning/video app built with Flutter and Node.js backend for the hackathon assignment.

## Architecture Overview

```
StreamSync Lite
├── frontend/          # Flutter mobile app
│   ├── lib/
│   │   ├── core/     # Core utilities, constants, themes
│   │   ├── data/     # Models, repositories, data sources
│   │   ├── domain/   # Business logic, entities, use cases
│   │   ├── presentation/ # UI, BLoC, ViewModels
│   │   └── main.dart
│   └── pubspec.yaml
├── backend/          # Node.js TypeScript backend
│   ├── src/
│   │   ├── auth/     # Authentication module
│   │   ├── users/    # User management
│   │   ├── videos/   # YouTube integration
│   │   ├── notifications/ # Push notification system
│   │   ├── common/   # Shared utilities
│   │   └── main.ts
│   ├── package.json
│   ├── Dockerfile
│   └── .env.example
└── docs/            # Architecture diagrams, API docs
```

## Features

- **Offline-first**: Local ORM caching with sync capabilities
- **Video Streaming**: Latest videos from YouTube channels via embedded player
- **Push Notifications**: Backend-only sending with FCM, local persistence
- **Test Push**: Profile area for authenticated users to test notifications
- **Real-time Sync**: Conflict resolution with Last-Write-Wins strategy

## Tech Stack

### Frontend (Flutter)
- **Architecture**: MVVM + BLoC hybrid pattern
- **State Management**: BLoC pattern with Cubit
- **Local Database**: Drift (SQLite) for offline-first approach
- **HTTP Client**: Dio with interceptors for auth and retries
- **Dependency Injection**: GetIt with Injectable
- **Push Notifications**: Firebase Messaging

### Backend (Node.js + TypeScript)
- **Framework**: NestJS for modular architecture
- **Database**: PostgreSQL with TypeORM
- **Authentication**: JWT tokens with refresh mechanism
- **Queue System**: DB-backed job queue for notifications
- **Push Service**: Firebase Admin SDK
- **Rate Limiting**: Built-in guards for API protection

### Cloud Infrastructure (AWS Free Tier)
- **Compute**: EC2 t2.micro or Elastic Beanstalk
- **Database**: RDS PostgreSQL Free Tier
- **Process Management**: PM2 with NGINX reverse proxy
- **Monitoring**: CloudWatch for logs and health checks

## Quick Start

### Prerequisites
- Flutter SDK (latest stable)
- Node.js 18+
- PostgreSQL
- Firebase project with Admin SDK key

### Backend Setup
```bash
cd backend
npm install
cp .env.example .env
# Configure environment variables
npm run start:dev
```

### Frontend Setup
```bash
cd frontend
flutter pub get
flutter run
```

## Environment Variables

### Backend (.env)
```
NODE_ENV=development
PORT=3000
DATABASE_URL=postgresql://user:pass@localhost:5432/streamsync
JWT_SECRET=your-jwt-secret
JWT_REFRESH_SECRET=your-refresh-secret
YOUTUBE_API_KEY=your-youtube-api-key
FIREBASE_PROJECT_ID=your-firebase-project
FIREBASE_PRIVATE_KEY_ID=your-private-key-id
FIREBASE_PRIVATE_KEY=your-private-key
FIREBASE_CLIENT_EMAIL=your-client-email
FIREBASE_CLIENT_ID=your-client-id
FIREBASE_AUTH_URI=https://accounts.google.com/o/oauth2/auth
FIREBASE_TOKEN_URI=https://oauth2.googleapis.com/token
```

## API Endpoints

- `POST /auth/register` - User registration
- `POST /auth/login` - User login
- `POST /auth/refresh` - Refresh JWT token
- `GET /videos/latest` - Get latest videos from channel
- `GET /videos/{id}` - Get video details
- `POST /videos/progress` - Update video progress
- `POST /users/{id}/fcm-token` - Register FCM token
- `GET /notifications` - Get user notifications
- `POST /notifications/send-test` - Send test notification
- `DELETE /notifications/{id}` - Delete notification

## Database Schema

### Core Tables
- `users` - User accounts and profiles
- `videos` - Video metadata from YouTube
- `progress` - User video watch progress
- `favorites` - User favorite videos
- `notifications` - Push notification records
- `notification_jobs` - Background job queue
- `fcm_tokens` - Device registration tokens

## Testing

### Frontend
```bash
cd frontend
flutter test
flutter test integration_test/
```

### Backend
```bash
cd backend
npm run test
npm run test:e2e
```

## Deployment

### AWS Free Tier Setup
1. Launch EC2 t2.micro instance
2. Setup RDS PostgreSQL Free Tier
3. Configure security groups and networking
4. Deploy with PM2 and NGINX
5. Setup CloudWatch monitoring

### Docker Deployment
```bash
cd backend
docker build -t streamsync-backend .
docker run -p 3000:3000 --env-file .env streamsync-backend
```

## Demo Video
[Link to demo video showing main features and Test Push functionality]

## Known Limitations
- FCM may not work on Android emulators (requires physical device)
- YouTube embed requires internet connection for video playback
- Rate limiting is set to 5 test notifications per minute per user

## License
This is a private project not to be used by anyone except the owner in anyways