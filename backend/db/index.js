// Shared PostgreSQL connection pool.
//
// Connection settings come from backend/.env (see .env.example):
//   PGHOST, PGPORT, PGUSER, PGPASSWORD, PGDATABASE
// The `pg` library reads those variable names by itself.

require('dotenv').config({ path: require('path').join(__dirname, '..', '.env') });

const { Pool } = require('pg');

const pool = new Pool({
  host: process.env.PGHOST || '127.0.0.1',
  port: Number(process.env.PGPORT) || 5432,
  user: process.env.PGUSER || 'postgres',
  database: process.env.PGDATABASE || 'smartplant',
  // password: read from PGPASSWORD
  ssl: process.env.PGSSL === 'true' ? { rejectUnauthorized: false } : undefined,
  max: 10,
});

pool.on('error', (err) => {
  console.error('PostgreSQL pool error:', err.message);
});

/** Runs one query: `await query('SELECT * FROM products WHERE id = $1', [id])`. */
function query(text, params) {
  return pool.query(text, params);
}

module.exports = { pool, query };
