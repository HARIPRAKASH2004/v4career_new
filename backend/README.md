# V4Career Backend

Node.js + Express + PostgreSQL backend for V4Career application.

## Prerequisites

- Node.js (v14+)
- PostgreSQL installed and running

## Setup

1. **Install Dependencies**:
   ```bash
   npm install
   ```

2. **Database Setup**:
   - Create a database named `v4career` in PostgreSQL.
   - Update the `.env` file with your PostgreSQL credentials (`DB_USER`, `DB_PASSWORD`, `DB_HOST`, `DB_PORT`).

3. **Environment Variables**:
   Ensure `.env` contains the following:
   ```env
   PORT=5000
   JWT_SECRET=v4career_secret_key_2026
   DB_USER=postgres
   DB_PASSWORD=root
   DB_HOST=localhost
   DB_PORT=5432
   DB_NAME=v4career

   # Email (Gmail)
   EMAIL_SERVICE=gmail
   EMAIL_USER=your_email@gmail.com
   EMAIL_PASS=your_app_password

   # WhatsApp (Twilio)
   TWILIO_ACCOUNT_SID=your_sid
   TWILIO_AUTH_TOKEN=your_token
   TWILIO_PHONE_NUMBER=your_twilio_whatsapp_number
   ```

4. **Run the Server**:
   ```bash
   npm run dev
   ```

## API Endpoints

- `POST /api/auth/signup-initial`: User registration (initial).
- `POST /api/auth/verify-otp`: Verify OTP and activate account.
- `POST /api/auth/login`: User login.
- `POST /api/student/enquiry`: Submit student enquiry (requires JWT).

## Firebase Integration (Data Store)

This backend integrates with Firebase Firestore for flexible data storage and retrieval.

### Setup
1. Create a Firebase project in the Firebase Console.
2. Generate a Service Account Key:
   - Go to Project Settings > Service Accounts.
   - Click "Generate New Private Key".
   - Save the file as `serviceAccountKey.json`.
3. Place `serviceAccountKey.json` in the `backend` directory (same level as `package.json`).

### API Endpoints
The following generic endpoints are available under `/api/data` for any collection (e.g., `users`, `products`, `logs`):

- `POST /api/data/:collectionName`: Create a new document.
  - Body: JSON object
- `GET /api/data/:collectionName`: Get all documents in a collection.
  - Query Params: Can be used for filtering (e.g., `?role=student`).
- `GET /api/data/:collectionName/:id`: Get a specific document by ID.
- `PUT /api/data/:collectionName/:id`: Update a document.
  - Body: JSON object (fields to update)
- `DELETE /api/data/:collectionName/:id`: Delete a document.

