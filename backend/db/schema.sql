-- SmartPlant database (PostgreSQL).
--
-- Running this file drops and recreates every table, so it wipes the data.
-- Run it with `npm run db:setup` from the backend folder, or paste it into
-- pgAdmin's Query Tool while connected to the `smartplant` database.

DROP SCHEMA IF EXISTS public CASCADE;
CREATE SCHEMA public;

-- ───────────────────────────── Types ─────────────────────────────

CREATE TYPE user_role      AS ENUM ('customer', 'admin', 'expert', 'courier', 'vendor');
CREATE TYPE order_status   AS ENUM ('processing', 'shipped', 'delivered', 'cancelled');
CREATE TYPE payment_method AS ENUM ('cash_on_delivery', 'card_on_delivery');
CREATE TYPE visit_status   AS ENUM ('pending', 'accepted', 'declined', 'done');
CREATE TYPE plant_light    AS ENUM ('low', 'medium', 'indirect', 'bright');
CREATE TYPE difficulty     AS ENUM ('easy', 'moderate', 'expert');
CREATE TYPE garden_event   AS ENUM ('watered', 'diagnosis', 'note');

-- ───────────────────────────── People ─────────────────────────────

-- Everyone who signs in: customers, admins, the engineer, couriers and
-- company accounts. `role` decides which part of the app they see.
CREATE TABLE users (
  id            BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  role          user_role   NOT NULL DEFAULT 'customer',
  full_name     TEXT        NOT NULL,
  full_name_ar  TEXT,
  email         TEXT        NOT NULL,
  password_hash TEXT,                      -- bcrypt; NULL for Google-only accounts
  phone         TEXT,
  city          TEXT,
  settings      JSONB       NOT NULL DEFAULT '{}',   -- app settings (reminders, units)
  read_notifications TEXT[] NOT NULL DEFAULT '{}',   -- notification keys already seen
  blocked       BOOLEAN     NOT NULL DEFAULT false, -- set by the admin; can't sign in
  created_at    TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE UNIQUE INDEX users_email_key ON users (lower(email));

-- "Forgot password" codes. Only a hash of the code is kept.
CREATE TABLE password_resets (
  id         BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  user_id    BIGINT      NOT NULL REFERENCES users (id) ON DELETE CASCADE,
  code_hash  TEXT        NOT NULL,
  attempts   SMALLINT    NOT NULL DEFAULT 0,  -- wrong guesses; locked after 5
  expires_at TIMESTAMPTZ NOT NULL,
  used_at    TIMESTAMPTZ
);

CREATE TABLE addresses (
  id         BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  user_id    BIGINT  NOT NULL REFERENCES users (id) ON DELETE CASCADE,
  label      TEXT    NOT NULL,
  city       TEXT    NOT NULL,
  street     TEXT    NOT NULL,
  phone      TEXT    NOT NULL,
  lat        DOUBLE PRECISION,
  lng        DOUBLE PRECISION,
  is_default BOOLEAN NOT NULL DEFAULT false
);
-- At most one default address per user.
CREATE UNIQUE INDEX addresses_one_default ON addresses (user_id) WHERE is_default;

-- ───────────────────────────── Companies and products ─────────────────────────────

-- Nurseries and shops that sell on SmartPlant. `user_id` is the company's
-- login; older suppliers without a dashboard have none.
CREATE TABLE companies (
  id           BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  name         TEXT    NOT NULL UNIQUE,
  city         TEXT,
  phone        TEXT,
  contact_name TEXT,
  user_id      BIGINT  UNIQUE REFERENCES users (id) ON DELETE SET NULL,
  approved     BOOLEAN NOT NULL DEFAULT false,
  created_at   TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- Product ids are the same slugs the app uses ('monstera', 'olive-tree').
CREATE TABLE products (
  id               TEXT PRIMARY KEY,
  company_id       BIGINT        NOT NULL REFERENCES companies (id),
  name             TEXT          NOT NULL,
  description_en   TEXT          NOT NULL DEFAULT '',
  description_ar   TEXT          NOT NULL DEFAULT '',
  image_asset      TEXT          NOT NULL,
  model_asset      TEXT,                   -- 3D model for the AR preview
  price            NUMERIC(10,2) NOT NULL CHECK (price >= 0),
  old_price        NUMERIC(10,2) CHECK (old_price > price),
  badge_label      TEXT,
  stock            INTEGER       NOT NULL DEFAULT 20 CHECK (stock >= 0),
  approved         BOOLEAN       NOT NULL DEFAULT true,  -- admin approves company products
  light            plant_light,            -- care facts: NULL for pots and sprays
  water_every_days INTEGER       CHECK (water_every_days > 0),
  difficulty       difficulty,
  pet_safe         BOOLEAN,
  -- What it treats, for the plant doctor's suggestions:
  -- fungus, pests, bacteria, rot, nutrients, water, sun.
  treats           TEXT[]        NOT NULL DEFAULT '{}',
  created_at       TIMESTAMPTZ   NOT NULL DEFAULT now()
);

CREATE TABLE product_categories (
  product_id TEXT NOT NULL REFERENCES products (id) ON DELETE CASCADE,
  category   TEXT NOT NULL CHECK (category IN (
               'indoor', 'lowLight', 'petFriendly', 'airPurifying',
               'succulents', 'outdoor', 'ceramics', 'treatments')),
  PRIMARY KEY (product_id, category)
);

-- One review per customer per product. The selling company can answer it.
CREATE TABLE product_reviews (
  id         BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  product_id TEXT        NOT NULL REFERENCES products (id) ON DELETE CASCADE,
  user_id    BIGINT      NOT NULL REFERENCES users (id) ON DELETE CASCADE,
  stars      SMALLINT    NOT NULL CHECK (stars BETWEEN 1 AND 5),
  body       TEXT        NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  edited_at  TIMESTAMPTZ,
  reply_body TEXT,
  replied_at TIMESTAMPTZ,
  UNIQUE (product_id, user_id)
);

-- The cart follows the account across devices.
CREATE TABLE cart_items (
  user_id    BIGINT  NOT NULL REFERENCES users (id) ON DELETE CASCADE,
  product_id TEXT    NOT NULL REFERENCES products (id) ON DELETE CASCADE,
  quantity   INTEGER NOT NULL CHECK (quantity > 0),
  PRIMARY KEY (user_id, product_id)
);

CREATE TABLE favorites (
  user_id    BIGINT NOT NULL REFERENCES users (id) ON DELETE CASCADE,
  product_id TEXT   NOT NULL REFERENCES products (id) ON DELETE CASCADE,
  PRIMARY KEY (user_id, product_id)
);

-- ───────────────────────────── Orders and delivery ─────────────────────────────

CREATE TABLE coupons (
  code         TEXT PRIMARY KEY,
  title_en     TEXT          NOT NULL,
  title_ar     TEXT          NOT NULL,
  percent      SMALLINT      CHECK (percent BETWEEN 1 AND 100),
  amount       NUMERIC(10,2) CHECK (amount > 0),
  min_subtotal NUMERIC(10,2) NOT NULL DEFAULT 0,
  starts_at    DATE          NOT NULL DEFAULT current_date,
  expires_at   DATE          NOT NULL,
  -- only for a customer's first order (a welcome offer)
  first_order_only BOOLEAN   NOT NULL DEFAULT false,
  -- a coupon is either a percentage or a fixed amount, never both
  CHECK ((percent IS NULL) <> (amount IS NULL)),
  CONSTRAINT coupons_dates_check CHECK (starts_at <= expires_at)
);

-- Courier profile: which cities they cover and whether they are working.
CREATE TABLE couriers (
  user_id      BIGINT  PRIMARY KEY REFERENCES users (id) ON DELETE CASCADE,
  vehicle_en   TEXT    NOT NULL,
  vehicle_ar   TEXT    NOT NULL,
  zone_name_en TEXT    NOT NULL,
  zone_name_ar TEXT    NOT NULL,
  on_shift     BOOLEAN NOT NULL DEFAULT true
);

CREATE TABLE courier_cities (
  courier_id BIGINT NOT NULL REFERENCES couriers (user_id) ON DELETE CASCADE,
  city       TEXT   NOT NULL,
  PRIMARY KEY (courier_id, city)
);

-- The delivery address is copied into the order, so editing or deleting an
-- address later never changes where an old order went.
-- Order codes people see: SP-1050, SP-1051, ...
CREATE SEQUENCE order_code_seq START 1050;

CREATE TABLE orders (
  id           BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  code         TEXT           NOT NULL UNIQUE
                              DEFAULT 'SP-' || nextval('order_code_seq'),
  customer_id  BIGINT         NOT NULL REFERENCES users (id),
  status       order_status   NOT NULL DEFAULT 'processing',
  payment      payment_method NOT NULL DEFAULT 'cash_on_delivery',
  ship_label   TEXT           NOT NULL,
  ship_city    TEXT           NOT NULL,
  ship_street  TEXT           NOT NULL,
  ship_phone   TEXT           NOT NULL,
  ship_lat     DOUBLE PRECISION,
  ship_lng     DOUBLE PRECISION,
  delivery_fee NUMERIC(10,2)  NOT NULL DEFAULT 0,
  discount     NUMERIC(10,2)  NOT NULL DEFAULT 0,
  coupon_code  TEXT           REFERENCES coupons (code),
  courier_id   BIGINT         REFERENCES couriers (user_id),
  created_at   TIMESTAMPTZ    NOT NULL DEFAULT now(),
  picked_up_at TIMESTAMPTZ,
  delivered_at TIMESTAMPTZ
);
CREATE INDEX orders_customer_idx ON orders (customer_id);
CREATE INDEX orders_courier_idx  ON orders (courier_id);

-- Name and price are copied too: a later price change must not alter old bills.
CREATE TABLE order_items (
  order_id    BIGINT        NOT NULL REFERENCES orders (id) ON DELETE CASCADE,
  product_id  TEXT          NOT NULL REFERENCES products (id),
  name        TEXT          NOT NULL,
  image_asset TEXT          NOT NULL,
  unit_price  NUMERIC(10,2) NOT NULL CHECK (unit_price >= 0),
  quantity    INTEGER       NOT NULL CHECK (quantity > 0),
  PRIMARY KEY (order_id, product_id)
);

-- ───────────────────────────── Engineer ─────────────────────────────

CREATE TABLE experts (
  user_id          BIGINT  PRIMARY KEY REFERENCES users (id) ON DELETE CASCADE,
  specialty        TEXT    NOT NULL,
  city_en          TEXT    NOT NULL,
  city_ar          TEXT    NOT NULL,
  years_experience INTEGER NOT NULL DEFAULT 0,
  bio_en           TEXT    NOT NULL DEFAULT '',
  bio_ar           TEXT    NOT NULL DEFAULT '',
  available        BOOLEAN NOT NULL DEFAULT true,
  approved         BOOLEAN NOT NULL DEFAULT false,
  -- Working hours: weekdays (1 = Monday ... 7 = Sunday) and two-hour windows.
  work_days        SMALLINT[] NOT NULL DEFAULT '{1,2,3,4,6,7}',
  work_slots       TEXT[]  NOT NULL DEFAULT ARRAY['09:00 – 11:00', '11:00 – 13:00', '13:00 – 15:00', '15:00 – 17:00']
);

CREATE TABLE expert_services (
  id         BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  expert_id  BIGINT NOT NULL REFERENCES experts (user_id) ON DELETE CASCADE,
  service_en TEXT   NOT NULL,
  service_ar TEXT   NOT NULL
);

CREATE TABLE expert_reviews (
  id         BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  expert_id  BIGINT      NOT NULL REFERENCES experts (user_id) ON DELETE CASCADE,
  user_id    BIGINT      NOT NULL REFERENCES users (id) ON DELETE CASCADE,
  stars      SMALLINT    NOT NULL CHECK (stars BETWEEN 1 AND 5),
  body       TEXT        NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- A conversation between the engineer and one customer or admin.
CREATE TABLE chat_threads (
  id         BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  expert_id  BIGINT      NOT NULL REFERENCES experts (user_id) ON DELETE CASCADE,
  other_id   BIGINT      NOT NULL REFERENCES users (id) ON DELETE CASCADE,
  topic      TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  UNIQUE (expert_id, other_id)
);

CREATE TABLE chat_messages (
  id         BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  thread_id  BIGINT      NOT NULL REFERENCES chat_threads (id) ON DELETE CASCADE,
  sender_id  BIGINT      NOT NULL REFERENCES users (id),
  body       TEXT        NOT NULL DEFAULT '',
  image_path TEXT,                          -- uploaded photo, if any
  sent_at    TIMESTAMPTZ NOT NULL DEFAULT now(),
  read_at    TIMESTAMPTZ,
  CHECK (body <> '' OR image_path IS NOT NULL)
);
CREATE INDEX chat_messages_thread_idx ON chat_messages (thread_id, sent_at);

CREATE TABLE visits (
  id          BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  expert_id   BIGINT       NOT NULL REFERENCES experts (user_id),
  customer_id BIGINT       NOT NULL REFERENCES users (id),
  day         DATE         NOT NULL,
  slot        TEXT         NOT NULL,       -- '09:00 – 11:00'
  label       TEXT,
  city        TEXT         NOT NULL,
  street      TEXT         NOT NULL,
  phone       TEXT         NOT NULL,
  lat         DOUBLE PRECISION,
  lng         DOUBLE PRECISION,
  note        TEXT         NOT NULL DEFAULT '',
  status      visit_status NOT NULL DEFAULT 'pending',
  created_at  TIMESTAMPTZ  NOT NULL DEFAULT now()
);
-- The engineer can't be booked twice for the same slot.
CREATE UNIQUE INDEX visits_slot_key ON visits (expert_id, day, slot)
  WHERE status IN ('pending', 'accepted');

-- ───────────────────────────── My garden ─────────────────────────────

CREATE TABLE garden_plants (
  id               BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  user_id          BIGINT      NOT NULL REFERENCES users (id) ON DELETE CASCADE,
  name             TEXT        NOT NULL,
  plant_type       TEXT,
  light            plant_light,             -- NULL: not known yet
  water_every_days INTEGER     CHECK (water_every_days > 0),
  last_watered     TIMESTAMPTZ,
  image_path       TEXT,
  created_at       TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- Photo check-ups from the plant doctor, saved to one of my plants.
CREATE TABLE plant_checkups (
  id         BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  user_id    BIGINT      NOT NULL REFERENCES users (id) ON DELETE CASCADE,
  plant_id   BIGINT      NOT NULL REFERENCES garden_plants (id) ON DELETE CASCADE,
  image_path TEXT,                          -- the photo, in /uploads
  healthy    BOOLEAN,
  confidence REAL,
  summary    TEXT        NOT NULL,
  diseases   JSONB       NOT NULL DEFAULT '[]',
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX plant_checkups_plant_idx ON plant_checkups (plant_id, created_at);

CREATE TABLE garden_events (
  id         BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  plant_id   BIGINT       NOT NULL REFERENCES garden_plants (id) ON DELETE CASCADE,
  kind       garden_event NOT NULL,
  body       TEXT,
  created_at TIMESTAMPTZ  NOT NULL DEFAULT now()
);
