# V4Career API Documentation (RESTful CRUD)

This project follows a strict RESTful architecture where each resource supports **GET, POST, PUT, and DELETE** endpoints at standard paths.

## 🔑 Authentication (`/api/auth`)
- **POST** `/signup`: Register a new user and login immediately.
- **POST** `/login`: Login with email/phone.
- **POST** `/signup-initial`: Start OTP registration.
- **POST** `/verify-otp`: Complete OTP registration.
- **POST** `/logout`: Invalidate session.
- **POST** `/refresh`: Get new JWT token.
- **GET** `/me`: Get profile of authenticated user.

## 👥 Clients (`/api/clients`)
- **POST** `/create`: Add a new client.
- **GET** `/all`: List all clients.
- **GET** `/id/:id`: Get details of a single client.
- **PUT** `/id/:id`: Update client information.
- **DELETE** `/id/:id`: Remove a client.

## 📅 Schedules (`/api/schedules`)
- **POST** `/book`: Book class dates and slots.
- **GET** `/my-schedules`: View current user's bookings.
- **PUT** `/id/:id`: Reschedule or change slot status.
- **DELETE** `/id/:id`: Cancel a booking.

## 📝 Enquiries (`/api/student`)
- **POST** `/enquiry`: Submit a new student enquiry.
- **GET** `/enquiries`: List all submitted enquiries (Staff/Admin).
- **GET** `/enquiry/:id`: View specific enquiry details.
- **DELETE** `/enquiry/:id`: Remove an enquiry record.

## 🛠️ User Management (`/api/users`)
- **GET** `/all`: List all registered users.
- **GET** `/id/:id`: View specific user profile.
- **PUT** `/id/:id`: Update user roles (e.g. promote to admin).
- **DELETE** `/id/:id`: Deactivate/Delete user account.

## 🔔 Notifications (`/api/notifications`)
- **POST** `/payment-success`: Trigger success notification.
- **POST** `/signup-otp`: Trigger OTP notification.
- **POST** `/announcement`: Send notification to multiple users.
- **GET** `/logs`: View all notification delivery logs.
- **DELETE** `/log/:id`: Remove a log entry.

## 📦 Generic Data (`/api/data`)
- **POST** `/:collectionName`: Create entry in any table.
- **GET** `/:collectionName`: Query any table.
- **GET** `/:collectionName/:id`: Get specific record.
- **PUT** `/:collectionName/:id`: Update specific record.
- **DELETE** `/:collectionName/:id`: Delete specific record.
