# V4Career Monolithic Project

This project uses a monolithic Node.js backend with Express and PostgreSQL.

## 🏗️ Architecture
- **Backend (Port 5000)**: Single entry point for all API requests.
- **Frontend (Flutter)**: Mobile and Web client.

## 🚀 How to Run

### 1. Backend Setup
Go to the backend directory and install dependencies:
```bash
cd backend
npm install
npm run dev
```

### 2. Configuration
Ensure your `.env` file in the `backend/` directory is correctly configured with your PostgreSQL credentials.

### 3. Flutter App
```bash
cd v4career_new-main
flutter run
```

The API will be listening on **`http://localhost:5000`**.
