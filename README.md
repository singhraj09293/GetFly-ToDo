# GetFly Personal To-Do App
Multi-user task manager where each user sees only their own tasks.

## Features
- Register, log in, log out
- Create, view, edit, delete, complete and reopen tasks (title, description, priority, due date/time)
- Pending, completed, overdue and upcoming views, search and priority filter
- Profile update and password change

## Technologies
Flutter, Node.js with Express.js, MongoDB (Mongoose), JWT, bcrypt

## Setup
Requirements: Node.js 18+, MongoDB (local or Atlas), Flutter (latest stable).

Backend:
```
cd backend
npm install
cp .env.example .env   # then edit the values
npm start
```
| Variable | Meaning |
|---|---|
| PORT | API port (default 5000) |
| MONGO_URI | MongoDB connection string |
| JWT_SECRET | Long random string for signing tokens |

Mobile app:
```
cd app
flutter create . --project-name getfly_todo
flutter pub add http shared_preferences
flutter run
```
The default API address `http://10.0.2.2:5000` works on the Android emulator. On a real phone (same Wi-Fi):
`flutter run --dart-define=API_URL=http://YOUR_PC_IP:5000`

For a release APK, add the INTERNET permission to `android/app/src/main/AndroidManifest.xml` and use an HTTPS backend.

## Structure
- `backend/server.js`: models, auth middleware, routes
- `app/lib/`: `main.dart` (login/register), `home.dart` (list, filters), `task_form.dart`, `profile.dart`, `api.dart` (HTTP and token)

## Accounts and privacy
Passwords are hashed with bcrypt. Login returns a JWT that the app sends with each request. The server takes the user ID from the verified token, never from the request body, and every task query includes it. Another user's task returns 404. Changing the password invalidates older tokens.

## Screenshots
Add images to `screenshots/`.
