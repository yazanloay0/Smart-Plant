// Accounts: sign in, sign up, "who am I", and forgot password.
//
//   POST /auth/login        { email, password }        -> { token, user }
//   POST /auth/register     { name, email, password }  -> { token, user }
//   GET  /auth/me           Authorization: Bearer ...  -> { user }
//   POST /auth/forgot       { email }                  -> { ok, devCode? }
//   POST /auth/verify-code  { email, code }            -> { ok }
//   POST /auth/reset        { email, code, password }  -> { ok }
//   POST /auth/check-password  { current }            (signed in) -> { ok }
//   POST /auth/change-password { current?, password } (signed in) -> { ok }
//   GET  /auth/google-config                           -> { clientId }
//   POST /auth/google       { accessToken }            -> { token, user, created }
//
// Errors are { detail, code }; the app turns `code` into Arabic or English.

const crypto = require('crypto');
const express = require('express');
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const db = require('../db');
const { mailReady, sendMail, resetCodeMail } = require('./mailer');

const router = express.Router();

const JWT_SECRET = process.env.JWT_SECRET;
const TOKEN_LIFE = '30d';
const CODE_LIFE_MIN = 10;
const MAX_CODE_TRIES = 5;
const EMAIL_RE = /^[\w.+-]+@[\w-]+(\.[\w-]+)+$/;

// Without an email account in .env (see mailer.js), outside production the
// reset code is returned in the response for the demo.
const SHOW_DEV_CODE = process.env.NODE_ENV !== 'production';
const GOOGLE_CLIENT_ID = process.env.GOOGLE_CLIENT_ID || '';

function fail(res, status, code, detail) {
  return res.status(status).json({ code, detail });
}

const cleanEmail = (v) => (typeof v === 'string' ? v.trim().toLowerCase() : '');
const text = (v) => (typeof v === 'string' ? v : '');

function publicUser(u) {
  return {
    id: Number(u.id),
    role: u.role,
    name: u.full_name,
    nameAr: u.full_name_ar,
    email: u.email,
    phone: u.phone,
    city: u.city,
    // Google-only accounts have none until they set one.
    hasPassword: Boolean(u.password_hash),
  };
}

function tokenFor(u) {
  return jwt.sign({ sub: String(u.id), role: u.role }, JWT_SECRET, {
    expiresIn: TOKEN_LIFE,
  });
}

/** Middleware: puts the signed-in user's id and role on req.auth. */
function requireAuth(req, res, next) {
  const m = /^Bearer (.+)$/.exec(req.get('Authorization') || '');
  if (!m) return fail(res, 401, 'no_token', 'Sign in first.');
  try {
    const p = jwt.verify(m[1], JWT_SECRET);
    req.auth = { userId: Number(p.sub), role: p.role };
    return next();
  } catch {
    return fail(res, 401, 'bad_token', 'Your session has ended. Sign in again.');
  }
}

/**
 * Middleware: only these roles may continue. Use after requireAuth:
 *   router.post('/x', requireAuth, requireRole('admin', 'vendor'), handler)
 */
function requireRole(...roles) {
  return (req, res, next) =>
    roles.includes(req.auth?.role)
      ? next()
      : fail(res, 403, 'forbidden', 'You do not have access to this.');
}

/** Middleware: reads the token when there is one, but never blocks. */
function optionalAuth(req, _res, next) {
  const m = /^Bearer (.+)$/.exec(req.get('Authorization') || '');
  if (m) {
    try {
      const p = jwt.verify(m[1], JWT_SECRET);
      req.auth = { userId: Number(p.sub), role: p.role };
    } catch {
      // An old or broken token just means "not signed in" here.
    }
  }
  next();
}

const findUser = async (email) =>
  (await db.query('SELECT * FROM users WHERE lower(email) = $1', [email])).rows[0];

// ───────────────────────── Sign in / sign up ─────────────────────────

router.post('/login', async (req, res) => {
  const email = cleanEmail(req.body?.email);
  const password = text(req.body?.password);
  if (!EMAIL_RE.test(email) || !password) {
    return fail(res, 400, 'bad_input', 'Enter your email and password.');
  }
  try {
    const user = await findUser(email);
    // Same answer for "no such email" and "wrong password", so the form
    // can't be used to find out who has an account.
    const ok = user?.password_hash && (await bcrypt.compare(password, user.password_hash));
    if (!ok) return fail(res, 401, 'bad_credentials', 'Wrong email or password.');
    if (user.blocked) return fail(res, 403, 'blocked', 'This account is blocked.');
    return res.json({ token: tokenFor(user), user: publicUser(user) });
  } catch (error) {
    console.error('Login failed:', error.message);
    return fail(res, 503, 'db_down', 'Could not reach the database.');
  }
});

router.post('/register', async (req, res) => {
  const name = text(req.body?.name).trim();
  const email = cleanEmail(req.body?.email);
  const password = text(req.body?.password);
  if (name.length < 2) return fail(res, 400, 'bad_name', 'Enter your full name.');
  if (!EMAIL_RE.test(email)) return fail(res, 400, 'bad_email', 'Enter a valid email.');
  if (password.length < 8) {
    return fail(res, 400, 'short_password', 'Password must be at least 8 characters.');
  }
  try {
    const hash = await bcrypt.hash(password, 10);
    // New sign-ups are always customers; staff accounts are made by an admin.
    const { rows } = await db.query(
      `INSERT INTO users (role, full_name, email, password_hash)
       VALUES ('customer', $1, $2, $3) RETURNING *`,
      [name, email, hash],
    );
    return res.status(201).json({ token: tokenFor(rows[0]), user: publicUser(rows[0]) });
  } catch (error) {
    if (error.code === '23505') {
      return fail(res, 409, 'email_taken', 'An account with this email already exists.');
    }
    console.error('Register failed:', error.message);
    return fail(res, 503, 'db_down', 'Could not reach the database.');
  }
});

router.get('/me', requireAuth, async (req, res) => {
  const { rows } = await db.query('SELECT * FROM users WHERE id = $1', [req.auth.userId]);
  if (!rows[0]) return fail(res, 401, 'bad_token', 'Account not found.');
  // A blocked account is signed out when the app next checks the session.
  if (rows[0].blocked) return fail(res, 401, 'blocked', 'This account is blocked.');
  return res.json({ user: publicUser(rows[0]) });
});

// ───────────────────────── Forgot password ─────────────────────────

router.post('/forgot', async (req, res) => {
  const email = cleanEmail(req.body?.email);
  if (!EMAIL_RE.test(email)) return fail(res, 400, 'bad_email', 'Enter a valid email.');
  try {
    const user = await findUser(email);
    // Unknown email: answer the same way, but create nothing.
    if (!user) return res.json({ ok: true });

    const code = String(crypto.randomInt(100000, 1000000));
    await db.query('UPDATE password_resets SET used_at = now() WHERE user_id = $1 AND used_at IS NULL', [user.id]);
    await db.query(
      `INSERT INTO password_resets (user_id, code_hash, expires_at)
       VALUES ($1, $2, now() + make_interval(mins => $3))`,
      [user.id, await bcrypt.hash(code, 10), CODE_LIFE_MIN],
    );
    if (mailReady) {
      try {
        await sendMail({ to: user.email, ...resetCodeMail(user.full_name, code, CODE_LIFE_MIN) });
        return res.json({ ok: true, sent: true });
      } catch (e) {
        console.error('Reset email not sent:', e.message);
        if (!SHOW_DEV_CODE) return fail(res, 503, 'mail_failed', 'Could not send the email.');
      }
    }
    return res.json(SHOW_DEV_CODE ? { ok: true, devCode: code } : { ok: true });
  } catch (error) {
    console.error('Forgot password failed:', error.message);
    return fail(res, 503, 'db_down', 'Could not reach the database.');
  }
});

/** Checks a reset code; returns the reset row, or sends the error itself. */
async function checkCode(req, res) {
  const email = cleanEmail(req.body?.email);
  const code = text(req.body?.code).trim();
  const user = EMAIL_RE.test(email) ? await findUser(email) : null;
  const { rows } = user
    ? await db.query(
        `SELECT * FROM password_resets
         WHERE user_id = $1 AND used_at IS NULL
         ORDER BY id DESC LIMIT 1`,
        [user.id],
      )
    : { rows: [] };
  const reset = rows[0];
  if (!reset) {
    fail(res, 400, 'bad_code', 'That code is not right.');
    return null;
  }
  if (new Date(reset.expires_at) < new Date() || reset.attempts >= MAX_CODE_TRIES) {
    fail(res, 400, 'code_expired', 'The code expired. Ask for a new one.');
    return null;
  }
  if (!(await bcrypt.compare(code, reset.code_hash))) {
    await db.query('UPDATE password_resets SET attempts = attempts + 1 WHERE id = $1', [reset.id]);
    fail(res, 400, 'bad_code', 'That code is not right.');
    return null;
  }
  return reset;
}

router.post('/verify-code', async (req, res) => {
  try {
    if (await checkCode(req, res)) res.json({ ok: true });
  } catch (error) {
    console.error('Verify code failed:', error.message);
    fail(res, 503, 'db_down', 'Could not reach the database.');
  }
});

router.post('/reset', async (req, res) => {
  const password = text(req.body?.password);
  if (password.length < 8) {
    return fail(res, 400, 'short_password', 'Password must be at least 8 characters.');
  }
  try {
    const reset = await checkCode(req, res);
    if (!reset) return undefined;
    await db.query('UPDATE users SET password_hash = $1 WHERE id = $2', [
      await bcrypt.hash(password, 10),
      reset.user_id,
    ]);
    await db.query('UPDATE password_resets SET used_at = now() WHERE id = $1', [reset.id]);
    return res.json({ ok: true });
  } catch (error) {
    console.error('Reset password failed:', error.message);
    return fail(res, 503, 'db_down', 'Could not reach the database.');
  }
});

// ───────────────────────── Change password ─────────────────────────

// Step 1 of "change password": is the current password right? The app asks
// for the new one only after this says yes.
router.post('/check-password', requireAuth, async (req, res) => {
  const current = text(req.body?.current);
  try {
    const { rows: [user] } = await db.query(
      'SELECT password_hash FROM users WHERE id = $1', [req.auth.userId]);
    if (!user) return fail(res, 401, 'bad_token', 'Account not found.');
    if (!user.password_hash) return res.json({ ok: true, hasPassword: false });
    if (!current || !(await bcrypt.compare(current, user.password_hash))) {
      return fail(res, 401, 'wrong_password', 'The current password is wrong.');
    }
    return res.json({ ok: true, hasPassword: true });
  } catch (error) {
    console.error('Password check failed:', error.message);
    return fail(res, 503, 'db_down', 'Could not reach the database.');
  }
});

router.post('/change-password', requireAuth, async (req, res) => {
  const current = text(req.body?.current);
  const password = text(req.body?.password);
  if (password.length < 8) {
    return fail(res, 400, 'short_password', 'Password must be at least 8 characters.');
  }
  try {
    const { rows: [user] } = await db.query('SELECT * FROM users WHERE id = $1', [req.auth.userId]);
    if (!user) return fail(res, 401, 'bad_token', 'Account not found.');
    // A Google-only account sets its first password without an old one.
    if (user.password_hash && !(await bcrypt.compare(current, user.password_hash))) {
      return fail(res, 400, 'wrong_password', 'The current password is not right.');
    }
    if (user.password_hash && (await bcrypt.compare(password, user.password_hash))) {
      return fail(res, 400, 'same_password', 'The new password is the same as the old one.');
    }
    await db.query('UPDATE users SET password_hash = $1 WHERE id = $2', [
      await bcrypt.hash(password, 10), user.id,
    ]);
    return res.json({ ok: true });
  } catch (error) {
    console.error('Change password failed:', error.message);
    return fail(res, 503, 'db_down', 'Could not reach the database.');
  }
});

// ───────────────────────── Sign in with Google ─────────────────────────

// The app asks for the client id, so it is set in one place (.env).
router.get('/google-config', (_req, res) => res.json({ clientId: GOOGLE_CLIENT_ID || null }));

/** Google's answer for [url] with the access token, or null. */
async function googleGet(url, accessToken) {
  try {
    const r = await fetch(url, {
      headers: accessToken ? { Authorization: `Bearer ${accessToken}` } : {},
      signal: AbortSignal.timeout(10_000),
    });
    return r.ok ? await r.json() : null;
  } catch {
    return null;
  }
}

router.post('/google', async (req, res) => {
  if (!GOOGLE_CLIENT_ID) return fail(res, 500, 'no_google', 'Google sign-in is not set up.');
  const accessToken = text(req.body?.accessToken);
  if (!accessToken) return fail(res, 400, 'bad_input', 'Missing Google token.');

  // The token must have been given to OUR app, not to another site.
  const info = await googleGet(
    `https://oauth2.googleapis.com/tokeninfo?access_token=${encodeURIComponent(accessToken)}`);
  if (!info || (info.aud !== GOOGLE_CLIENT_ID && info.azp !== GOOGLE_CLIENT_ID)) {
    return fail(res, 401, 'bad_google', 'Google did not confirm the sign-in.');
  }
  const g = await googleGet('https://www.googleapis.com/oauth2/v3/userinfo', accessToken);
  const email = cleanEmail(g?.email);
  if (!g || !EMAIL_RE.test(email) || g.email_verified === false) {
    return fail(res, 401, 'bad_google', 'Google did not share a verified email.');
  }
  try {
    let user = await findUser(email);
    const created = !user;
    if (!user) {
      // First time: a customer account with no password.
      const name = text(g.name).trim() || email.split('@')[0];
      ({ rows: [user] } = await db.query(
        `INSERT INTO users (role, full_name, email) VALUES ('customer', $1, $2) RETURNING *`,
        [name, email]));
    }
    if (user.blocked) return fail(res, 403, 'blocked', 'This account is blocked.');
    return res.json({ token: tokenFor(user), user: publicUser(user), created });
  } catch (error) {
    console.error('Google sign-in failed:', error.message);
    return fail(res, 503, 'db_down', 'Could not reach the database.');
  }
});

module.exports = { router, requireAuth, requireRole, optionalAuth };
