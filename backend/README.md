# CRUD Mobile - Backend

Simple Node.js + Express backend for the CRUD mobile Flutter app.

Features:
- MongoDB (Mongoose) user model: username, email, password, image
- Image upload (Multer) stored in `/uploads`
- CRUD endpoints and login (JWT)

Quick start

1. Copy `.env.example` to `.env` and edit values (MONGODB_URI, JWT_SECRET).
2. Install dependencies:

```
cd backend
npm install
```

3. Start server:

```
npm run dev   # requires nodemon (dev)
npm start     # production
```

API endpoints (prefix /api)
- POST /users         - create user (form-data: username,email,password,image)
- GET  /users         - list users
- GET  /users/:id     - get user
- PUT  /users/:id     - update user (form-data for image)
- DELETE /users/:id   - delete user
- POST /auth/login    - login (json: email,password)
