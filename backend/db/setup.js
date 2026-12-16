// Creates the `smartplant` database (if needed), builds the tables and fills
// them with the sample data.
//
//   npm run db:setup
//
// Warning: it rebuilds every table, so anything already in the database is
// replaced by the sample data.

const fs = require('fs');
const path = require('path');
require('dotenv').config({ path: path.join(__dirname, '..', '.env') });
const { Client } = require('pg');

const DB = process.env.PGDATABASE || 'smartplant';

function settings(database) {
  return {
    host: process.env.PGHOST || '127.0.0.1',
    port: Number(process.env.PGPORT) || 5432,
    user: process.env.PGUSER || 'postgres',
    password: process.env.PGPASSWORD,
    database,
    ssl: process.env.PGSSL === 'true' ? { rejectUnauthorized: false } : undefined,
  };
}

async function main() {
  // schema.sql wipes the database it runs in; never point it at another one.
  if (!/^smartplant/i.test(DB)) {
    throw new Error(
      `PGDATABASE is "${DB}". This script only runs on a database whose name ` +
        'starts with "smartplant", because it deletes all tables first.',
    );
  }
  if (!process.env.PGPASSWORD) {
    throw new Error('PGPASSWORD is empty in backend/.env (the postgres password you chose when installing PostgreSQL).');
  }

  // 1. Create the database if it isn't there yet.
  const admin = new Client(settings('postgres'));
  await admin.connect();
  const found = await admin.query('SELECT 1 FROM pg_database WHERE datname = $1', [DB]);
  if (found.rowCount === 0) {
    // Identifiers can't be query parameters; DB was checked above.
    await admin.query(`CREATE DATABASE "${DB}" ENCODING 'UTF8'`);
    console.log(`Created database ${DB}.`);
  } else {
    console.log(`Database ${DB} already exists, rebuilding its tables.`);
  }
  await admin.end();

  // 2. Tables, then sample data.
  const db = new Client(settings(DB));
  await db.connect();
  for (const file of ['schema.sql', 'seed.sql', 'seed-extra.sql', 'seed-treatments.sql']) {
    const sql = fs.readFileSync(path.join(__dirname, file), 'utf8');
    await db.query(sql);
    console.log(`Ran ${file}.`);
  }

  const { rows } = await db.query(`
    SELECT relname AS table, n_live_tup AS rows
    FROM pg_stat_user_tables ORDER BY relname`);
  // One query at a time: a single client can't run them in parallel.
  const counts = [];
  for (const r of rows) {
    const c = await db.query(`SELECT count(*)::int AS n FROM "${r.table}"`);
    counts.push(`${r.table}: ${c.rows[0].n}`);
  }
  console.log('\nTables:\n  ' + counts.join('\n  '));
  await db.end();
  console.log('\nDone. Open pgAdmin and refresh Databases to see it.');
}

main().catch((err) => {
  if (err.code === '28P01') {
    console.error('Wrong PostgreSQL password. Check PGPASSWORD in backend/.env.');
  } else if (err.code === 'ECONNREFUSED') {
    console.error('Could not reach PostgreSQL on port 5432. Is the service running?');
  } else {
    console.error(err.message);
  }
  process.exit(1);
});
