const { Pool } = require('pg');
require('dotenv').config();

const pool = new Pool({
  user: process.env.DB_USER,
  host: process.env.DB_HOST,
  database: process.env.DB_NAME,
  password: process.env.DB_PASSWORD,
  port: process.env.DB_PORT,
});

const initDb = async () => {
  const client = await pool.connect();
  try {
    // Users table
    await client.query(`
      CREATE TABLE IF NOT EXISTS users (
        id SERIAL PRIMARY KEY,
        name VARCHAR(100) NOT NULL,
        email VARCHAR(100) UNIQUE NOT NULL,
        phone VARCHAR(20) UNIQUE NOT NULL,
        password VARCHAR(255) NOT NULL,
        role VARCHAR(20) DEFAULT 'student',
        is_verified BOOLEAN DEFAULT FALSE,
        address TEXT,
        is_whatsapp_no BOOLEAN DEFAULT TRUE,
        auth_provider VARCHAR(20) DEFAULT 'local',
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
      );
    `);

    // Ensure columns exist (for existing tables)
    await client.query('ALTER TABLE users ADD COLUMN IF NOT EXISTS address TEXT');
    await client.query('ALTER TABLE users ADD COLUMN IF NOT EXISTS is_whatsapp_no BOOLEAN DEFAULT TRUE');
    await client.query('ALTER TABLE users ADD COLUMN IF NOT EXISTS auth_provider VARCHAR(20) DEFAULT \'local\'');
    await client.query('ALTER TABLE users ADD COLUMN IF NOT EXISTS is_verified BOOLEAN DEFAULT FALSE');

    // OTPs table
    await client.query(`
      CREATE TABLE IF NOT EXISTS otps (
        id SERIAL PRIMARY KEY,
        phone VARCHAR(20) NOT NULL,
        otp VARCHAR(6) NOT NULL,
        expiry TIMESTAMP NOT NULL,
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
      );
    `);

    // Enquiries table
    await client.query(`
      CREATE TABLE IF NOT EXISTS enquiries (
        id SERIAL PRIMARY KEY,
        user_id INTEGER REFERENCES users(id),
        details JSONB NOT NULL,
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
      );
    `);

    // Notification Logs table
    await client.query(`
      CREATE TABLE IF NOT EXISTS notification_logs (
        id SERIAL PRIMARY KEY,
        user_id INTEGER REFERENCES users(id),
        type VARCHAR(20) NOT NULL, -- 'email', 'whatsapp', 'sms'
        message TEXT NOT NULL,
        status VARCHAR(20) NOT NULL, -- 'sent', 'failed'
        error_details TEXT,
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
      );
    `);

    // Clients table
    await client.query(`
      CREATE TABLE IF NOT EXISTS clients (
        id SERIAL PRIMARY KEY,
        name VARCHAR(100) NOT NULL,
        email VARCHAR(100) UNIQUE NOT NULL,
        mobile VARCHAR(20) UNIQUE NOT NULL,
        phone_no VARCHAR(20),
        whatsapp BOOLEAN DEFAULT FALSE,
        location VARCHAR(255),
        website VARCHAR(255),
        remarks TEXT,
        notes TEXT,
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
      );
    `);

    await client.query('ALTER TABLE clients ADD COLUMN IF NOT EXISTS mobile VARCHAR(20)');
    await client.query('ALTER TABLE clients ADD COLUMN IF NOT EXISTS phone_no VARCHAR(20)');
    await client.query('ALTER TABLE clients ADD COLUMN IF NOT EXISTS whatsapp BOOLEAN DEFAULT FALSE');
    await client.query('ALTER TABLE clients ADD COLUMN IF NOT EXISTS location VARCHAR(255)');
    await client.query('ALTER TABLE clients ADD COLUMN IF NOT EXISTS website VARCHAR(255)');
    await client.query('ALTER TABLE clients ADD COLUMN IF NOT EXISTS remarks TEXT');
    await client.query('ALTER TABLE clients ADD COLUMN IF NOT EXISTS notes TEXT');

    // Schedules table
    await client.query(`
      CREATE TABLE IF NOT EXISTS schedules (
        id SERIAL PRIMARY KEY,
        user_id INTEGER REFERENCES users(id),
        dates DATE[] NOT NULL,
        time_slot VARCHAR(100) NOT NULL,
        status VARCHAR(20) DEFAULT 'scheduled',
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
      );
    `);

    console.log('Database tables initialized');
  } finally {
    client.release();
  }
};

module.exports = {
  pool,
  initDb
};
