# GetFly Personal To-Do App

A multi-user task manager built with Flutter, Node.js and MongoDB. Each user signs in to their own account and can access only their own tasks.

## Features
- User registration, login and logout
- Create, view, edit and delete tasks
- Mark tasks as complete or reopen them
- Title, description, priority and due date/time for each task
- Pending, completed, overdue and upcoming views
- Search by title or description, filter by priority
- View and update profile, change password

## Technologies
- **Mobile app:** Flutter, Riverpod, Dio, shared_preferences
- **Backend:** Node.js, Express.js, JWT, bcryptjs
- **Database:** MongoDB (Mongoose)

## Setup
Requirements: Node.js 18+, Flutter SDK, Android SDK, and MongoDB (local or Atlas).

### 1. Backend
```
cd backend
npm install
copy .env.example .env      # macOS/Linux: cp .env.example .env
npm start
```

Set these in `backend/.env`:

| Variable | Description |
|---|---|
| `PORT` | Server port, default 5000 |
| `MONGO_URI` | MongoDB connection string |
| `JWT_SECRET` | Long random string used to sign login tokens |

With Atlas, also add your IP address under Network Access.

### 2. Mobile app
```
cd app
flutter create . --project-name getfly_todo
flutter pub get
flutter run
```

The backend address is `baseUrl` in `lib/service/api_service.dart`.

- **Phone over USB:** keep `http://localhost:5000/api` and run `adb reverse tcp:5000 tcp:5000`.
- **Android emulator:** use `http://10.0.2.2:5000/api`.

## Project structure
```
backend/
  server.js            models, auth middleware, API routes
  .env.example         sample environment variables
app/lib/
  main.dart            app start, login and register screen
  auth.dart            login state (Riverpod)
  home.dart            task list, search and filters
  task_form.dart       add and edit task
  profile.dart         profile and password
  widgets.dart         shared widgets
  service/api_service.dart   API calls
```

## Accounts and private tasks
- Passwords are stored as bcrypt hashes.
- Login and registration return a JWT, which the app stores and sends with each request. It expires after 7 days.
- The backend takes the user ID from the verified token.
- Every task query is limited to that user ID, so requesting another user's task returns "Task not found".

## Screenshots
| Login | Tasks | Add task | Profile |
|---|---|---|---|
| ![Login](assets/screenshots/login.jpg) | ![Tasks](assets/screenshots/home.jpg) | ![Detail task](assets/screenshots/detailTask.jpg) | ![Add task](assets/screenshots/addTask.jpg) | ![Profile](assets/screenshots/profile.jpg) |
