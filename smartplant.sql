--
-- PostgreSQL database dump
--

\restrict 8m6JhvxyJOAGRYIN3NlYN6dMGYnEiOhRKjEfMBdxQY6RiCtcGXmP1U28lwfMlMn

-- Dumped from database version 19.0
-- Dumped by pg_dump version 19.0

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

ALTER TABLE IF EXISTS ONLY public.visits DROP CONSTRAINT IF EXISTS visits_expert_id_fkey;
ALTER TABLE IF EXISTS ONLY public.visits DROP CONSTRAINT IF EXISTS visits_customer_id_fkey;
ALTER TABLE IF EXISTS ONLY public.products DROP CONSTRAINT IF EXISTS products_company_id_fkey;
ALTER TABLE IF EXISTS ONLY public.product_variants DROP CONSTRAINT IF EXISTS product_variants_product_id_fkey;
ALTER TABLE IF EXISTS ONLY public.product_reviews DROP CONSTRAINT IF EXISTS product_reviews_user_id_fkey;
ALTER TABLE IF EXISTS ONLY public.product_reviews DROP CONSTRAINT IF EXISTS product_reviews_product_id_fkey;
ALTER TABLE IF EXISTS ONLY public.product_questions DROP CONSTRAINT IF EXISTS product_questions_user_id_fkey;
ALTER TABLE IF EXISTS ONLY public.product_questions DROP CONSTRAINT IF EXISTS product_questions_product_id_fkey;
ALTER TABLE IF EXISTS ONLY public.product_questions DROP CONSTRAINT IF EXISTS product_questions_answered_by_fkey;
ALTER TABLE IF EXISTS ONLY public.product_offers DROP CONSTRAINT IF EXISTS product_offers_product_id_fkey;
ALTER TABLE IF EXISTS ONLY public.product_offers DROP CONSTRAINT IF EXISTS product_offers_company_id_fkey;
ALTER TABLE IF EXISTS ONLY public.product_categories DROP CONSTRAINT IF EXISTS product_categories_product_id_fkey;
ALTER TABLE IF EXISTS ONLY public.posts DROP CONSTRAINT IF EXISTS posts_user_id_fkey;
ALTER TABLE IF EXISTS ONLY public.posts DROP CONSTRAINT IF EXISTS posts_company_id_fkey;
ALTER TABLE IF EXISTS ONLY public.post_likes DROP CONSTRAINT IF EXISTS post_likes_user_id_fkey;
ALTER TABLE IF EXISTS ONLY public.post_likes DROP CONSTRAINT IF EXISTS post_likes_post_id_fkey;
ALTER TABLE IF EXISTS ONLY public.post_comments DROP CONSTRAINT IF EXISTS post_comments_user_id_fkey;
ALTER TABLE IF EXISTS ONLY public.post_comments DROP CONSTRAINT IF EXISTS post_comments_post_id_fkey;
ALTER TABLE IF EXISTS ONLY public.plant_checkups DROP CONSTRAINT IF EXISTS plant_checkups_user_id_fkey;
ALTER TABLE IF EXISTS ONLY public.plant_checkups DROP CONSTRAINT IF EXISTS plant_checkups_plant_id_fkey;
ALTER TABLE IF EXISTS ONLY public.password_resets DROP CONSTRAINT IF EXISTS password_resets_user_id_fkey;
ALTER TABLE IF EXISTS ONLY public.orders DROP CONSTRAINT IF EXISTS orders_customer_id_fkey;
ALTER TABLE IF EXISTS ONLY public.orders DROP CONSTRAINT IF EXISTS orders_courier_id_fkey;
ALTER TABLE IF EXISTS ONLY public.orders DROP CONSTRAINT IF EXISTS orders_coupon_code_fkey;
ALTER TABLE IF EXISTS ONLY public.order_items DROP CONSTRAINT IF EXISTS order_items_variant_id_fkey;
ALTER TABLE IF EXISTS ONLY public.order_items DROP CONSTRAINT IF EXISTS order_items_product_id_fkey;
ALTER TABLE IF EXISTS ONLY public.order_items DROP CONSTRAINT IF EXISTS order_items_order_id_fkey;
ALTER TABLE IF EXISTS ONLY public.order_company_ready DROP CONSTRAINT IF EXISTS order_company_ready_order_id_fkey;
ALTER TABLE IF EXISTS ONLY public.order_company_ready DROP CONSTRAINT IF EXISTS order_company_ready_company_id_fkey;
ALTER TABLE IF EXISTS ONLY public.notifications DROP CONSTRAINT IF EXISTS notifications_user_id_fkey;
ALTER TABLE IF EXISTS ONLY public.garden_plants DROP CONSTRAINT IF EXISTS garden_plants_user_id_fkey;
ALTER TABLE IF EXISTS ONLY public.garden_events DROP CONSTRAINT IF EXISTS garden_events_plant_id_fkey;
ALTER TABLE IF EXISTS ONLY public.feedback DROP CONSTRAINT IF EXISTS feedback_user_id_fkey;
ALTER TABLE IF EXISTS ONLY public.feedback DROP CONSTRAINT IF EXISTS feedback_replied_by_fkey;
ALTER TABLE IF EXISTS ONLY public.favorites DROP CONSTRAINT IF EXISTS favorites_user_id_fkey;
ALTER TABLE IF EXISTS ONLY public.favorites DROP CONSTRAINT IF EXISTS favorites_product_id_fkey;
ALTER TABLE IF EXISTS ONLY public.experts DROP CONSTRAINT IF EXISTS experts_user_id_fkey;
ALTER TABLE IF EXISTS ONLY public.expert_services DROP CONSTRAINT IF EXISTS expert_services_expert_id_fkey;
ALTER TABLE IF EXISTS ONLY public.expert_reviews DROP CONSTRAINT IF EXISTS expert_reviews_user_id_fkey;
ALTER TABLE IF EXISTS ONLY public.expert_reviews DROP CONSTRAINT IF EXISTS expert_reviews_expert_id_fkey;
ALTER TABLE IF EXISTS ONLY public.expert_blocked_slots DROP CONSTRAINT IF EXISTS expert_blocked_slots_expert_id_fkey;
ALTER TABLE IF EXISTS ONLY public.couriers DROP CONSTRAINT IF EXISTS couriers_user_id_fkey;
ALTER TABLE IF EXISTS ONLY public.courier_cities DROP CONSTRAINT IF EXISTS courier_cities_courier_id_fkey;
ALTER TABLE IF EXISTS ONLY public.companies DROP CONSTRAINT IF EXISTS companies_user_id_fkey;
ALTER TABLE IF EXISTS ONLY public.chat_threads DROP CONSTRAINT IF EXISTS chat_threads_other_id_fkey;
ALTER TABLE IF EXISTS ONLY public.chat_threads DROP CONSTRAINT IF EXISTS chat_threads_expert_id_fkey;
ALTER TABLE IF EXISTS ONLY public.chat_threads DROP CONSTRAINT IF EXISTS chat_threads_company_id_fkey;
ALTER TABLE IF EXISTS ONLY public.chat_messages DROP CONSTRAINT IF EXISTS chat_messages_thread_id_fkey;
ALTER TABLE IF EXISTS ONLY public.chat_messages DROP CONSTRAINT IF EXISTS chat_messages_sender_id_fkey;
ALTER TABLE IF EXISTS ONLY public.cart_items DROP CONSTRAINT IF EXISTS cart_items_variant_id_fkey;
ALTER TABLE IF EXISTS ONLY public.cart_items DROP CONSTRAINT IF EXISTS cart_items_user_id_fkey;
ALTER TABLE IF EXISTS ONLY public.cart_items DROP CONSTRAINT IF EXISTS cart_items_product_id_fkey;
ALTER TABLE IF EXISTS ONLY public.addresses DROP CONSTRAINT IF EXISTS addresses_user_id_fkey;
DROP INDEX IF EXISTS public.visits_slot_key;
DROP INDEX IF EXISTS public.users_email_key;
DROP INDEX IF EXISTS public.product_variants_product;
DROP INDEX IF EXISTS public.product_questions_product_idx;
DROP INDEX IF EXISTS public.product_offers_product_idx;
DROP INDEX IF EXISTS public.posts_created_idx;
DROP INDEX IF EXISTS public.posts_company_idx;
DROP INDEX IF EXISTS public.post_comments_post_idx;
DROP INDEX IF EXISTS public.plant_checkups_plant_idx;
DROP INDEX IF EXISTS public.orders_customer_idx;
DROP INDEX IF EXISTS public.orders_courier_idx;
DROP INDEX IF EXISTS public.order_items_line;
DROP INDEX IF EXISTS public.notifications_user;
DROP INDEX IF EXISTS public.feedback_user_idx;
DROP INDEX IF EXISTS public.chat_threads_company_other;
DROP INDEX IF EXISTS public.chat_messages_thread_idx;
DROP INDEX IF EXISTS public.cart_items_line;
DROP INDEX IF EXISTS public.addresses_one_default;
ALTER TABLE IF EXISTS ONLY public.visits DROP CONSTRAINT IF EXISTS visits_pkey;
ALTER TABLE IF EXISTS ONLY public.users DROP CONSTRAINT IF EXISTS users_pkey;
ALTER TABLE IF EXISTS ONLY public.products DROP CONSTRAINT IF EXISTS products_pkey;
ALTER TABLE IF EXISTS ONLY public.product_variants DROP CONSTRAINT IF EXISTS product_variants_pkey;
ALTER TABLE IF EXISTS ONLY public.product_reviews DROP CONSTRAINT IF EXISTS product_reviews_product_id_user_id_key;
ALTER TABLE IF EXISTS ONLY public.product_reviews DROP CONSTRAINT IF EXISTS product_reviews_pkey;
ALTER TABLE IF EXISTS ONLY public.product_questions DROP CONSTRAINT IF EXISTS product_questions_pkey;
ALTER TABLE IF EXISTS ONLY public.product_offers DROP CONSTRAINT IF EXISTS product_offers_pkey;
ALTER TABLE IF EXISTS ONLY public.product_categories DROP CONSTRAINT IF EXISTS product_categories_pkey;
ALTER TABLE IF EXISTS ONLY public.posts DROP CONSTRAINT IF EXISTS posts_pkey;
ALTER TABLE IF EXISTS ONLY public.post_likes DROP CONSTRAINT IF EXISTS post_likes_pkey;
ALTER TABLE IF EXISTS ONLY public.post_comments DROP CONSTRAINT IF EXISTS post_comments_pkey;
ALTER TABLE IF EXISTS ONLY public.plant_checkups DROP CONSTRAINT IF EXISTS plant_checkups_pkey;
ALTER TABLE IF EXISTS ONLY public.password_resets DROP CONSTRAINT IF EXISTS password_resets_pkey;
ALTER TABLE IF EXISTS ONLY public.orders DROP CONSTRAINT IF EXISTS orders_pkey;
ALTER TABLE IF EXISTS ONLY public.orders DROP CONSTRAINT IF EXISTS orders_code_key;
ALTER TABLE IF EXISTS ONLY public.order_items DROP CONSTRAINT IF EXISTS order_items_pkey;
ALTER TABLE IF EXISTS ONLY public.order_company_ready DROP CONSTRAINT IF EXISTS order_company_ready_pkey;
ALTER TABLE IF EXISTS ONLY public.notifications DROP CONSTRAINT IF EXISTS notifications_pkey;
ALTER TABLE IF EXISTS ONLY public.garden_plants DROP CONSTRAINT IF EXISTS garden_plants_pkey;
ALTER TABLE IF EXISTS ONLY public.garden_events DROP CONSTRAINT IF EXISTS garden_events_pkey;
ALTER TABLE IF EXISTS ONLY public.feedback DROP CONSTRAINT IF EXISTS feedback_pkey;
ALTER TABLE IF EXISTS ONLY public.favorites DROP CONSTRAINT IF EXISTS favorites_pkey;
ALTER TABLE IF EXISTS ONLY public.experts DROP CONSTRAINT IF EXISTS experts_pkey;
ALTER TABLE IF EXISTS ONLY public.expert_services DROP CONSTRAINT IF EXISTS expert_services_pkey;
ALTER TABLE IF EXISTS ONLY public.expert_reviews DROP CONSTRAINT IF EXISTS expert_reviews_pkey;
ALTER TABLE IF EXISTS ONLY public.expert_blocked_slots DROP CONSTRAINT IF EXISTS expert_blocked_slots_pkey;
ALTER TABLE IF EXISTS ONLY public.couriers DROP CONSTRAINT IF EXISTS couriers_pkey;
ALTER TABLE IF EXISTS ONLY public.courier_cities DROP CONSTRAINT IF EXISTS courier_cities_pkey;
ALTER TABLE IF EXISTS ONLY public.coupons DROP CONSTRAINT IF EXISTS coupons_pkey;
ALTER TABLE IF EXISTS ONLY public.companies DROP CONSTRAINT IF EXISTS companies_user_id_key;
ALTER TABLE IF EXISTS ONLY public.companies DROP CONSTRAINT IF EXISTS companies_pkey;
ALTER TABLE IF EXISTS ONLY public.companies DROP CONSTRAINT IF EXISTS companies_name_key;
ALTER TABLE IF EXISTS ONLY public.chat_threads DROP CONSTRAINT IF EXISTS chat_threads_pkey;
ALTER TABLE IF EXISTS ONLY public.chat_threads DROP CONSTRAINT IF EXISTS chat_threads_expert_id_other_id_key;
ALTER TABLE IF EXISTS ONLY public.chat_messages DROP CONSTRAINT IF EXISTS chat_messages_pkey;
ALTER TABLE IF EXISTS ONLY public.addresses DROP CONSTRAINT IF EXISTS addresses_pkey;
ALTER TABLE IF EXISTS public.product_variants ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.notifications ALTER COLUMN id DROP DEFAULT;
DROP TABLE IF EXISTS public.visits;
DROP TABLE IF EXISTS public.users;
DROP TABLE IF EXISTS public.products;
DROP SEQUENCE IF EXISTS public.product_variants_id_seq;
DROP TABLE IF EXISTS public.product_variants;
DROP TABLE IF EXISTS public.product_reviews;
DROP TABLE IF EXISTS public.product_questions;
DROP TABLE IF EXISTS public.product_offers;
DROP TABLE IF EXISTS public.product_categories;
DROP TABLE IF EXISTS public.posts;
DROP TABLE IF EXISTS public.post_likes;
DROP TABLE IF EXISTS public.post_comments;
DROP TABLE IF EXISTS public.plant_checkups;
DROP TABLE IF EXISTS public.password_resets;
DROP TABLE IF EXISTS public.orders;
DROP TABLE IF EXISTS public.order_items;
DROP TABLE IF EXISTS public.order_company_ready;
DROP SEQUENCE IF EXISTS public.order_code_seq;
DROP SEQUENCE IF EXISTS public.notifications_id_seq;
DROP TABLE IF EXISTS public.notifications;
DROP TABLE IF EXISTS public.garden_plants;
DROP TABLE IF EXISTS public.garden_events;
DROP TABLE IF EXISTS public.feedback;
DROP TABLE IF EXISTS public.favorites;
DROP TABLE IF EXISTS public.experts;
DROP TABLE IF EXISTS public.expert_services;
DROP TABLE IF EXISTS public.expert_reviews;
DROP TABLE IF EXISTS public.expert_blocked_slots;
DROP TABLE IF EXISTS public.couriers;
DROP TABLE IF EXISTS public.courier_cities;
DROP TABLE IF EXISTS public.coupons;
DROP TABLE IF EXISTS public.companies;
DROP TABLE IF EXISTS public.chat_threads;
DROP TABLE IF EXISTS public.chat_messages;
DROP TABLE IF EXISTS public.cart_items;
DROP TABLE IF EXISTS public.addresses;
DROP TYPE IF EXISTS public.visit_status;
DROP TYPE IF EXISTS public.user_role;
DROP TYPE IF EXISTS public.plant_light;
DROP TYPE IF EXISTS public.payment_method;
DROP TYPE IF EXISTS public.order_status;
DROP TYPE IF EXISTS public.garden_event;
DROP TYPE IF EXISTS public.difficulty;
-- *not* dropping schema, since initdb creates it
--
-- Name: public; Type: SCHEMA; Schema: -; Owner: -
--

-- *not* creating schema, since initdb creates it


--
-- Name: SCHEMA public; Type: COMMENT; Schema: -; Owner: -
--

COMMENT ON SCHEMA public IS '';


--
-- Name: difficulty; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.difficulty AS ENUM (
    'easy',
    'moderate',
    'expert'
);


--
-- Name: garden_event; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.garden_event AS ENUM (
    'watered',
    'diagnosis',
    'note'
);


--
-- Name: order_status; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.order_status AS ENUM (
    'processing',
    'shipped',
    'delivered',
    'cancelled'
);


--
-- Name: payment_method; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.payment_method AS ENUM (
    'cash_on_delivery',
    'card_on_delivery'
);


--
-- Name: plant_light; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.plant_light AS ENUM (
    'low',
    'medium',
    'indirect',
    'bright'
);


--
-- Name: user_role; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.user_role AS ENUM (
    'customer',
    'admin',
    'expert',
    'courier',
    'vendor'
);


--
-- Name: visit_status; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.visit_status AS ENUM (
    'pending',
    'accepted',
    'declined',
    'done'
);


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: addresses; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.addresses (
    id bigint NOT NULL,
    user_id bigint NOT NULL,
    label text NOT NULL,
    city text NOT NULL,
    street text NOT NULL,
    phone text NOT NULL,
    lat double precision,
    lng double precision,
    is_default boolean DEFAULT false NOT NULL
);


--
-- Name: addresses_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.addresses ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.addresses_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: cart_items; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.cart_items (
    user_id bigint NOT NULL,
    product_id text NOT NULL,
    quantity integer NOT NULL,
    variant_id bigint,
    CONSTRAINT cart_items_quantity_check CHECK ((quantity > 0))
);


--
-- Name: chat_messages; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.chat_messages (
    id bigint NOT NULL,
    thread_id bigint NOT NULL,
    sender_id bigint NOT NULL,
    body text DEFAULT ''::text NOT NULL,
    image_path text,
    sent_at timestamp with time zone DEFAULT now() NOT NULL,
    read_at timestamp with time zone,
    CONSTRAINT chat_messages_check CHECK (((body <> ''::text) OR (image_path IS NOT NULL)))
);


--
-- Name: chat_messages_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.chat_messages ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.chat_messages_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: chat_threads; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.chat_threads (
    id bigint NOT NULL,
    expert_id bigint,
    other_id bigint NOT NULL,
    topic text,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    company_id bigint,
    CONSTRAINT chat_threads_one_side CHECK (((expert_id IS NULL) <> (company_id IS NULL)))
);


--
-- Name: chat_threads_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.chat_threads ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.chat_threads_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: companies; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.companies (
    id bigint NOT NULL,
    name text NOT NULL,
    city text,
    phone text,
    contact_name text,
    user_id bigint,
    approved boolean DEFAULT false NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    logo_url text,
    about text,
    address text,
    lat double precision,
    lng double precision
);


--
-- Name: companies_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.companies ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.companies_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: coupons; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.coupons (
    code text NOT NULL,
    title_en text NOT NULL,
    title_ar text NOT NULL,
    percent smallint,
    amount numeric(10,2),
    min_subtotal numeric(10,2) DEFAULT 0 NOT NULL,
    expires_at date NOT NULL,
    starts_at date DEFAULT CURRENT_DATE NOT NULL,
    first_order_only boolean DEFAULT false NOT NULL,
    CONSTRAINT coupons_amount_check CHECK ((amount > (0)::numeric)),
    CONSTRAINT coupons_check CHECK (((percent IS NULL) <> (amount IS NULL))),
    CONSTRAINT coupons_dates_check CHECK ((starts_at <= expires_at)),
    CONSTRAINT coupons_percent_check CHECK (((percent >= 1) AND (percent <= 100)))
);


--
-- Name: courier_cities; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.courier_cities (
    courier_id bigint NOT NULL,
    city text NOT NULL
);


--
-- Name: couriers; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.couriers (
    user_id bigint NOT NULL,
    vehicle_en text NOT NULL,
    vehicle_ar text NOT NULL,
    zone_name_en text NOT NULL,
    zone_name_ar text NOT NULL,
    on_shift boolean DEFAULT true NOT NULL
);


--
-- Name: expert_blocked_slots; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.expert_blocked_slots (
    expert_id bigint NOT NULL,
    day date NOT NULL,
    slot text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: expert_reviews; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.expert_reviews (
    id bigint NOT NULL,
    expert_id bigint NOT NULL,
    user_id bigint NOT NULL,
    stars smallint NOT NULL,
    body text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    reply text,
    replied_at timestamp with time zone,
    CONSTRAINT expert_reviews_stars_check CHECK (((stars >= 1) AND (stars <= 5)))
);


--
-- Name: expert_reviews_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.expert_reviews ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.expert_reviews_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: expert_services; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.expert_services (
    id bigint NOT NULL,
    expert_id bigint NOT NULL,
    service_en text NOT NULL,
    service_ar text NOT NULL
);


--
-- Name: expert_services_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.expert_services ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.expert_services_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: experts; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.experts (
    user_id bigint NOT NULL,
    specialty text NOT NULL,
    city_en text NOT NULL,
    city_ar text NOT NULL,
    years_experience integer DEFAULT 0 NOT NULL,
    bio_en text DEFAULT ''::text NOT NULL,
    bio_ar text DEFAULT ''::text NOT NULL,
    available boolean DEFAULT true NOT NULL,
    approved boolean DEFAULT false NOT NULL,
    photo_url text,
    work_days smallint[] DEFAULT '{1,2,3,4,6,7}'::smallint[] NOT NULL,
    work_slots text[] DEFAULT ARRAY['09:00 – 11:00'::text, '11:00 – 13:00'::text, '13:00 – 15:00'::text, '15:00 – 17:00'::text] NOT NULL
);


--
-- Name: favorites; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.favorites (
    user_id bigint NOT NULL,
    product_id text NOT NULL
);


--
-- Name: feedback; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.feedback (
    id bigint NOT NULL,
    user_id bigint NOT NULL,
    kind text NOT NULL,
    subject text NOT NULL,
    body text NOT NULL,
    order_id text,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    reply text,
    replied_by bigint,
    replied_at timestamp with time zone,
    closed boolean DEFAULT false NOT NULL,
    CONSTRAINT feedback_kind_check CHECK ((kind = ANY (ARRAY['complaint'::text, 'suggestion'::text, 'praise'::text])))
);


--
-- Name: feedback_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.feedback ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.feedback_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: garden_events; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.garden_events (
    id bigint NOT NULL,
    plant_id bigint NOT NULL,
    kind public.garden_event NOT NULL,
    body text,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: garden_events_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.garden_events ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.garden_events_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: garden_plants; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.garden_plants (
    id bigint NOT NULL,
    user_id bigint NOT NULL,
    name text NOT NULL,
    plant_type text,
    light public.plant_light,
    water_every_days integer,
    last_watered timestamp with time zone,
    image_path text,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT garden_plants_water_every_days_check CHECK ((water_every_days > 0))
);


--
-- Name: garden_plants_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.garden_plants ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.garden_plants_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: notifications; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.notifications (
    id bigint NOT NULL,
    user_id bigint NOT NULL,
    kind text NOT NULL,
    title_en text NOT NULL,
    title_ar text NOT NULL,
    body text DEFAULT ''::text NOT NULL,
    link text,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    read_at timestamp with time zone
);


--
-- Name: notifications_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.notifications_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: notifications_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.notifications_id_seq OWNED BY public.notifications.id;


--
-- Name: order_code_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.order_code_seq
    START WITH 1050
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: order_company_ready; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.order_company_ready (
    order_id bigint NOT NULL,
    company_id bigint NOT NULL,
    ready_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: order_items; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.order_items (
    order_id bigint NOT NULL,
    product_id text NOT NULL,
    name text NOT NULL,
    image_asset text NOT NULL,
    unit_price numeric(10,2) NOT NULL,
    quantity integer NOT NULL,
    id bigint NOT NULL,
    variant_id bigint,
    variant_label text,
    unavailable_at timestamp with time zone,
    unavailable_note text,
    CONSTRAINT order_items_quantity_check CHECK ((quantity > 0)),
    CONSTRAINT order_items_unit_price_check CHECK ((unit_price >= (0)::numeric))
);


--
-- Name: order_items_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.order_items ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.order_items_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: orders; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.orders (
    id bigint NOT NULL,
    code text DEFAULT ('SP-'::text || nextval('public.order_code_seq'::regclass)) NOT NULL,
    customer_id bigint NOT NULL,
    status public.order_status DEFAULT 'processing'::public.order_status NOT NULL,
    payment public.payment_method DEFAULT 'cash_on_delivery'::public.payment_method NOT NULL,
    ship_label text NOT NULL,
    ship_city text NOT NULL,
    ship_street text NOT NULL,
    ship_phone text NOT NULL,
    ship_lat double precision,
    ship_lng double precision,
    delivery_fee numeric(10,2) DEFAULT 0 NOT NULL,
    discount numeric(10,2) DEFAULT 0 NOT NULL,
    coupon_code text,
    courier_id bigint,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    picked_up_at timestamp with time zone,
    delivered_at timestamp with time zone
);


--
-- Name: orders_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.orders ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.orders_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: password_resets; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.password_resets (
    id bigint NOT NULL,
    user_id bigint NOT NULL,
    code_hash text NOT NULL,
    expires_at timestamp with time zone NOT NULL,
    used_at timestamp with time zone,
    attempts smallint DEFAULT 0 NOT NULL
);


--
-- Name: password_resets_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.password_resets ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.password_resets_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: plant_checkups; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.plant_checkups (
    id bigint NOT NULL,
    user_id bigint NOT NULL,
    plant_id bigint NOT NULL,
    image_path text,
    healthy boolean,
    confidence real,
    summary text NOT NULL,
    diseases jsonb DEFAULT '[]'::jsonb NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: plant_checkups_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.plant_checkups ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.plant_checkups_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: post_comments; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.post_comments (
    id bigint NOT NULL,
    post_id bigint NOT NULL,
    user_id bigint NOT NULL,
    body text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: post_comments_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.post_comments ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.post_comments_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: post_likes; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.post_likes (
    post_id bigint NOT NULL,
    user_id bigint NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: posts; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.posts (
    id bigint NOT NULL,
    user_id bigint NOT NULL,
    company_id bigint,
    body text NOT NULL,
    image_url text,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: posts_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.posts ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.posts_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: product_categories; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.product_categories (
    product_id text NOT NULL,
    category text NOT NULL,
    CONSTRAINT product_categories_category_check CHECK ((category = ANY (ARRAY['indoor'::text, 'lowLight'::text, 'petFriendly'::text, 'airPurifying'::text, 'succulents'::text, 'outdoor'::text, 'ceramics'::text, 'treatments'::text, 'rare'::text, 'trees'::text, 'seeds'::text, 'tools'::text, 'fertilizers'::text])))
);


--
-- Name: product_offers; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.product_offers (
    id bigint NOT NULL,
    company_id bigint NOT NULL,
    product_id text NOT NULL,
    percent smallint NOT NULL,
    starts_at date NOT NULL,
    ends_at date NOT NULL,
    note text DEFAULT ''::text NOT NULL,
    status text DEFAULT 'pending'::text NOT NULL,
    admin_note text,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    decided_at timestamp with time zone,
    CONSTRAINT product_offers_check CHECK ((starts_at <= ends_at)),
    CONSTRAINT product_offers_percent_check CHECK (((percent >= 5) AND (percent <= 70))),
    CONSTRAINT product_offers_status_check CHECK ((status = ANY (ARRAY['pending'::text, 'approved'::text, 'rejected'::text])))
);


--
-- Name: product_offers_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.product_offers ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.product_offers_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: product_questions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.product_questions (
    id bigint NOT NULL,
    product_id text NOT NULL,
    user_id bigint NOT NULL,
    body text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    answer text,
    answered_by bigint,
    answered_at timestamp with time zone
);


--
-- Name: product_questions_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.product_questions ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.product_questions_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: product_reviews; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.product_reviews (
    id bigint NOT NULL,
    product_id text NOT NULL,
    user_id bigint NOT NULL,
    stars smallint NOT NULL,
    body text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    edited_at timestamp with time zone,
    reply_body text,
    replied_at timestamp with time zone,
    CONSTRAINT product_reviews_stars_check CHECK (((stars >= 1) AND (stars <= 5)))
);


--
-- Name: product_reviews_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.product_reviews ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.product_reviews_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: product_variants; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.product_variants (
    id bigint NOT NULL,
    product_id text NOT NULL,
    label text NOT NULL,
    price numeric(10,2) NOT NULL,
    stock integer DEFAULT 0 NOT NULL,
    sort integer DEFAULT 0 NOT NULL,
    archived boolean DEFAULT false NOT NULL,
    CONSTRAINT product_variants_price_check CHECK ((price >= (0)::numeric)),
    CONSTRAINT product_variants_stock_check CHECK ((stock >= 0))
);


--
-- Name: product_variants_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.product_variants_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: product_variants_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.product_variants_id_seq OWNED BY public.product_variants.id;


--
-- Name: products; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.products (
    id text NOT NULL,
    company_id bigint NOT NULL,
    name text NOT NULL,
    description_en text DEFAULT ''::text NOT NULL,
    description_ar text DEFAULT ''::text NOT NULL,
    image_asset text NOT NULL,
    model_asset text,
    price numeric(10,2) NOT NULL,
    old_price numeric(10,2),
    badge_label text,
    stock integer DEFAULT 20 NOT NULL,
    approved boolean DEFAULT true NOT NULL,
    light public.plant_light,
    water_every_days integer,
    difficulty public.difficulty,
    pet_safe boolean,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    treats text[] DEFAULT '{}'::text[] NOT NULL,
    name_ar text,
    archived boolean DEFAULT false NOT NULL,
    CONSTRAINT products_check CHECK ((old_price > price)),
    CONSTRAINT products_price_check CHECK ((price >= (0)::numeric)),
    CONSTRAINT products_stock_check CHECK ((stock >= 0)),
    CONSTRAINT products_water_every_days_check CHECK ((water_every_days > 0))
);


--
-- Name: users; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.users (
    id bigint NOT NULL,
    role public.user_role DEFAULT 'customer'::public.user_role NOT NULL,
    full_name text NOT NULL,
    full_name_ar text,
    email text NOT NULL,
    password_hash text,
    phone text,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    city text,
    settings jsonb DEFAULT '{}'::jsonb NOT NULL,
    read_notifications text[] DEFAULT '{}'::text[] NOT NULL,
    blocked boolean DEFAULT false NOT NULL
);


--
-- Name: users_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.users ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.users_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: visits; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.visits (
    id bigint NOT NULL,
    expert_id bigint NOT NULL,
    customer_id bigint NOT NULL,
    day date NOT NULL,
    slot text NOT NULL,
    city text NOT NULL,
    street text NOT NULL,
    phone text NOT NULL,
    note text DEFAULT ''::text NOT NULL,
    status public.visit_status DEFAULT 'pending'::public.visit_status NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    label text,
    lat double precision,
    lng double precision,
    report_diagnosis text,
    report_steps text,
    report_products text[] DEFAULT '{}'::text[] NOT NULL,
    follow_up date,
    reported_at timestamp with time zone
);


--
-- Name: visits_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.visits ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.visits_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: notifications id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.notifications ALTER COLUMN id SET DEFAULT nextval('public.notifications_id_seq'::regclass);


--
-- Name: product_variants id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_variants ALTER COLUMN id SET DEFAULT nextval('public.product_variants_id_seq'::regclass);


--
-- Data for Name: addresses; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.addresses (id, user_id, label, city, street, phone, lat, lng, is_default) FROM stdin;
2	9	Work	Ramallah	Al-Irsal St., Building 3	+970 59 123 4567	31.9073	35.2069	f
1	9	Home	Nablus	Rafidia St. 14	+970 59 123 4567	32.2262	35.2381	t
5	21	البيت	Nablus	نابلس	0594556827	32.22096553406379	35.24780382380022	t
6	25	البيت	Nablus	شارع عمان	0555555555	32.229080464439896	35.250863054664975	t
9	31	البيت	Nablus	نابلس	+972594556827	32.22724626640304	35.29981136848272	t
10	39	البيت	Nablus	شارع المياه	970594556827	32.227181523705994	35.29989379262145	t
11	42	المنزل	Nablus	فلاح	056666666	32.22757318421873	35.29942076681993	t
\.


--
-- Data for Name: cart_items; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.cart_items (user_id, product_id, quantity, variant_id) FROM stdin;
39	peace-lily	2	\N
42	philodendron-pink-princess	1	\N
21	monstera	1	\N
21	product-d59e	1	\N
42	alocasia-black-velvet	1	\N
25	olive-tree	1	\N
25	bird-of-paradise	1	\N
30	peace-lily	1	\N
31	peace-lily	1	\N
\.


--
-- Data for Name: chat_messages; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.chat_messages (id, thread_id, sender_id, body, image_path, sent_at, read_at) FROM stdin;
2	2	9	مرحبا باشمهندس، أوراق الـ Peace Lily عندي صار عليها بقع بنية عالأطراف. شو السبب؟	\N	2026-11-29 09:28:49.496957+02	2026-11-29 09:28:49.496957+02
3	2	3	أهلين! غالباً من الري الزايد أو مي فيها كلور. خلّي التربة تنشف من فوق قبل ما تسقي، واستعملي مي مقعّدة يوم. ابعتيلي صورة قريبة للورقة إذا ضلت.	\N	2026-11-29 09:58:49.496957+02	2026-11-29 12:45:48.685681+02
7	2	9	محمود	\N	2026-11-29 15:04:53.348956+02	2026-11-29 15:05:38.269223+02
8	2	3	هلل	\N	2026-11-29 15:05:49.739246+02	2026-12-03 09:39:07.706113+02
9	2	3		/uploads/1795957556145-23b6f50eef3f.png	2026-11-29 15:05:56.198699+02	2026-12-03 09:39:07.706113+02
14	13	9	يعطيكم العافيه	\N	2026-12-01 12:51:50.107329+02	2026-12-03 10:47:28.82238+02
17	13	7	هلا	\N	2026-12-03 15:42:42.412451+02	2026-12-03 15:44:24.404022+02
15	2	9	هاي	\N	2026-12-03 09:45:10.066169+02	2026-12-03 16:06:51.476304+02
16	2	9		/uploads/1796283914333-3aaf6a5f6c69.png	2026-12-03 09:45:14.387373+02	2026-12-03 16:06:51.476304+02
1	1	1	مرحبا باشمهندس محمود، بدنا نضيف أطقم ري بالتنقيط للمتجر. بتقدر تقترحلنا شو الأنسب للبلكونات؟	\N	2026-11-29 11:28:49.496957+02	2026-12-05 10:55:53.77127+02
18	18	39	يعطيك العافيه	\N	2026-12-05 12:21:56.264672+02	\N
\.


--
-- Data for Name: chat_threads; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.chat_threads (id, expert_id, other_id, topic, created_at, company_id) FROM stdin;
13	\N	9	\N	2026-12-01 12:51:41.214595+02	2
1	3	1	Drip kits	2026-11-29 09:28:49.496957+02	\N
2	3	9	Peace Lily	2026-11-29 09:28:49.496957+02	\N
18	3	39	\N	2026-12-05 12:21:48.069732+02	\N
\.


--
-- Data for Name: companies; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.companies (id, name, city, phone, contact_name, user_id, approved, created_at, logo_url, about, address, lat, lng) FROM stdin;
1	مشتل عرفة – نابلس	Nablus	\N	Samer Odeh	6	t	2026-11-29 10:01:03.0399+02	assets/images/logos/arafeh.jpg	جميع أنواع الزهور والورود والأشتال والأشجار المثمرة، وتنسيق حدائق.	نابلس، شارع فيصل، بجانب المجمع الشرقي	32.2228	35.2712
3	شركة يو اف (YF) للمواد الزراعية	Tulkarm	0599 826 552	Khaled Jarrar	8	t	2026-11-29 10:01:03.0399+02	assets/images/logos/uf.jpg	مواد زراعية وأسمدة وماكينات رش.	طولكرم، شارع نابلس	32.3125	35.039
5	Flora Botanics	Ramallah	\N	\N	\N	t	2026-11-29 10:01:03.0399+02	\N	\N	\N	31.905	35.205
7	Agricare – شركة السبع انترناشيونال	Qalqilya	0595 196 477	\N	26	t	2026-11-29 10:01:03.0399+02	assets/images/logos/sabi.jpg	الرائدة في فلسطين في استيراد وتسويق وتوزيع المدخلات الزراعية، بشراكات مع منتجين عالميين مرموقين.	قلقيلية، شارع السبع	32.1897	34.976
2	محلات خلفة للمواد الزراعية وتنسيق الحدائق	Nablus	059 856 0575	Rania Tamimi	7	t	2026-11-29 10:01:03.0399+02	assets/images/logos/khilfeh.jpg	منذ عام 1977 نرافق المزارع بخبرة راسخة: أجود الأدوية الزراعية والأسمدة والبذور.	نابلس، أرض الغزالية مقابل الغرفة التجارية · فرع دوار الحسبة	32.2219	35.261
10	جابي	نابلس	0594556827	احمد الجابي	28	t	2026-12-02 15:57:32.361353+02	\N	\N	\N	\N	\N
4	Agrimatco Palestine – مقدادي	\N	04 243 4041	\N	27	t	2026-11-29 10:01:03.0399+02	assets/images/logos/miqdadi.jpg	بذور وأسمدة ومبيدات وأدوات زراعية احترافية.	\N	\N	\N
\.


--
-- Data for Name: coupons; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.coupons (code, title_en, title_ar, percent, amount, min_subtotal, expires_at, starts_at, first_order_only) FROM stdin;
OLIVE10	10% off during the olive harvest	خصم 10% بموسم قطف الزيتون	10	\N	0.00	2026-11-30	2026-10-01	f
WELCOME5	₪20 off your first order over ₪100	خصم ₪20 على أول طلب إلك فوق ₪100	\N	20.00	100.00	2027-03-31	2026-01-01	t
BALCONY15	15% off orders over ₪250	خصم 15% على الطلب فوق ₪250	15	\N	250.00	2027-01-15	2026-11-01	f
\.


--
-- Data for Name: courier_cities; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.courier_cities (courier_id, city) FROM stdin;
4	Nablus
4	Asira ash-Shamaliya
4	Tubas
4	Jenin
4	Tulkarm
4	Qalqilya
5	Ramallah
5	Bethlehem
5	Hebron
\.


--
-- Data for Name: couriers; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.couriers (user_id, vehicle_en, vehicle_ar, zone_name_en, zone_name_ar, on_shift) FROM stdin;
4	Motorbike	دراجة نارية	Nablus and the north	نابلس والشمال	t
5	Delivery van	فان توصيل	Ramallah and the south	رام الله والجنوب	t
\.


--
-- Data for Name: expert_blocked_slots; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.expert_blocked_slots (expert_id, day, slot, created_at) FROM stdin;
\.


--
-- Data for Name: expert_reviews; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.expert_reviews (id, expert_id, user_id, stars, body, created_at, reply, replied_at) FROM stdin;
\.


--
-- Data for Name: expert_services; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.expert_services (id, expert_id, service_en, service_ar) FROM stdin;
11	3	تشخيص أمراض النبات	تشخيص أمراض النبات
12	3	التربة وخطة التسميد	التربة وخطة التسميد
13	3	الزيتون والأشجار المثمرة	الزيتون والأشجار المثمرة
14	3	نصائح الري	نصائح الري
15	3	استشارة حديقة منزلية	استشارة حديقة منزلية
\.


--
-- Data for Name: experts; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.experts (user_id, specialty, city_en, city_ar, years_experience, bio_en, bio_ar, available, approved, photo_url, work_days, work_slots) FROM stdin;
3	agronomist	عصيرة الشمالية	عصيرة الشمالية	10	مهندس زراعي من عصيرة الشمالية. أمراض النبات والآفات، التربة والتسميد، أشجار الزيتون والأشجار المثمرة، الري والحدائق المنزلية.	مهندس زراعي من عصيرة الشمالية. أمراض النبات والآفات، التربة والتسميد، أشجار الزيتون والأشجار المثمرة، الري والحدائق المنزلية.	t	t	\N	{1,2,3,4,6,7}	{"09:00 – 11:00","11:00 – 13:00","13:00 – 15:00","15:00 – 17:00"}
\.


--
-- Data for Name: favorites; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.favorites (user_id, product_id) FROM stdin;
9	pothos
9	monstera-albo
\.


--
-- Data for Name: feedback; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.feedback (id, user_id, kind, subject, body, order_id, created_at, reply, replied_by, replied_at, closed) FROM stdin;
6	7	complaint	احمد	احمد م برد	\N	2026-12-03 12:47:24.201181+02	\N	\N	\N	t
\.


--
-- Data for Name: garden_events; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.garden_events (id, plant_id, kind, body, created_at) FROM stdin;
17	8	watered	\N	2026-12-03 11:55:09.77119+02
18	8	note	نصائح العناية:\n• اسقّيها كل أسبوع أو لما تحسّ إنّ طبقة التراب الفوقانية ناشفة\n• حطّها بضوء غير مباشر وشامِل، وتجنّب الشمس المباشرة اللي بتحرق الورق\n• غيّر التربة كل سنة وحط سماد سائل خفيف بالربيع لتقوّي النمو	2026-12-03 11:55:09.833351+02
19	8	watered	\N	2026-12-03 15:21:48.209309+02
20	9	watered	\N	2026-12-06 15:32:09.847507+02
21	9	note	نصائح العناية:\n• اسقِ النبات عندما يجفّ سطح التربة بعمق حوالي 2 سم.\n• ضعه في ضوء غير مباشر ساطع وتجنّب الشمس المباشرة لتفادي احتراق الأوراق.\n• استخدم تربة جيدة الصرف وزود الوعاء بفتحات لتصريف الماء.	2026-12-06 15:32:09.883866+02
22	10	watered	\N	2026-12-06 15:33:18.182026+02
23	10	note	نصائح العناية:\n• اسقِ النبات عندما يجفّ سطح التربة بوصة واحدة.\n• ضعه في ضوء ساطع مباشر لساعاتٍ عدة يوميًا.\n• استخدم تربة جيدة الصرف ولا تترك الماء يتجمع في الوعاء.	2026-12-06 15:33:18.223928+02
24	11	watered	\N	2026-12-06 15:34:43.664226+02
25	11	note	نصائح العناية:\n• اسقِ الشجرة بكمية كافية لتبلل التربة بعمق ثم اتركها تجف بين الريّات.\n• ضع الشجرة في مكان يتعرض لست ساعات على الأقل من أشعة الشمس المباشرة يوميًا.\n• استخدم تربة جيدة الصرف وغنية بالمواد العضوية لتعزيز نمو الجذور.	2026-12-06 15:34:43.700482+02
\.


--
-- Data for Name: garden_plants; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.garden_plants (id, user_id, name, plant_type, light, water_every_days, last_watered, image_path, created_at) FROM stdin;
8	9	مونستيرا	نبتة داخلية	indirect	7	2026-12-03 15:21:48.209309+02	/uploads/1796291702227-33a720ee5921.png	2026-12-03 11:55:09.77119+02
9	42	إبيبرمنوم	نبتة داخلية	indirect	7	2026-12-06 15:32:09.847507+02	/uploads/1796563895799-fa22c58a1873.png	2026-12-06 15:32:09.847507+02
10	42	جرانيوم	نبتة داخلية	bright	7	2026-12-06 15:33:18.182026+02	/uploads/1796563954423-e73af774e480.png	2026-12-06 15:33:18.182026+02
11	42	زيتون	شجرة زيتون	bright	30	2026-12-06 15:34:43.664226+02	/uploads/1796564055427-7e15396ba17a.png	2026-12-06 15:34:43.664226+02
\.


--
-- Data for Name: notifications; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.notifications (id, user_id, kind, title_en, title_ar, body, link, created_at, read_at) FROM stdin;
26	1	order	New order SP-1067	طلب جديد SP-1067	₪535.5	order:SP-1067	2026-12-03 16:02:48.792188+02	2026-12-03 16:03:46.800986+02
23	1	order	New order SP-1066	طلب جديد SP-1066	₪412.25	order:SP-1066	2026-12-03 15:56:30.089199+02	2026-12-03 15:56:55.991055+02
21	6	review	New 2-star review	تقييم جديد 2 نجوم	ما شاء الله نبات جميل	reviews	2026-12-03 15:18:57.194797+02	2026-12-03 15:58:00.989893+02
22	6	order	New order SP-1066	طلب جديد SP-1066	مونستيرا ألبو (مبرقشة)، مشمش مستكاوي	order:SP-1066	2026-12-03 15:56:30.089199+02	2026-12-03 15:58:00.989893+02
25	6	order	New order SP-1067	طلب جديد SP-1067	ألوكاسيا بلاك فيلفت، مونستيرا ألبو (مبرقشة)	order:SP-1067	2026-12-03 16:02:48.792188+02	2026-12-05 10:57:32.706184+02
38	6	review	New 4-star review	تقييم جديد 4 نجوم	كم حجمها ؟	reviews	2026-12-05 12:16:46.905258+02	2026-12-05 12:23:58.498008+02
39	6	question	New question about a product	سؤال جديد عن منتج	هل بتعيش على البلكونه؟	questions	2026-12-05 12:17:10.979759+02	2026-12-05 12:23:58.498008+02
40	6	order	New order SP-1069	طلب جديد SP-1069	زاميا (ZZ)، مونستيرا ألبو (مبرقشة)، أنثوريوم كريستالينوم، مقص تقليم	order:SP-1069	2026-12-05 12:20:57.219238+02	2026-12-05 12:23:58.498008+02
45	6	delivery	Courier picked up SP-1069	المندوب استلم الطلب SP-1069	طلع للزبون — براء أبو حليمة	order:SP-1069	2026-12-05 12:30:16.897171+02	\N
47	6	order	Order SP-1069 delivered	انسلّم الطلب SP-1069 للزبون	تم التوصيل — براء أبو حليمة	order:SP-1069	2026-12-05 12:30:48.349674+02	\N
44	4	delivery	New delivery: SP-1069	توصيلة جديدة إلك: SP-1069	Nablus · شارع المياه · 970594556827	order:SP-1069	2026-12-05 12:27:46.876285+02	2026-12-05 12:31:36.161439+02
51	6	delivery	Courier picked up SP-1067	المندوب استلم الطلب SP-1067	طلع للزبون — براء أبو حليمة	order:SP-1067	2026-12-05 12:31:47.966858+02	\N
52	6	order	Order SP-1067 delivered	انسلّم الطلب SP-1067 للزبون	تم التوصيل — براء أبو حليمة	order:SP-1067	2026-12-05 12:31:50.177222+02	\N
55	6	order	New order SP-1070	طلب جديد SP-1070	نخلة مجهول (فسيلة)	order:SP-1070	2026-12-05 12:47:59.913593+02	\N
42	1	order	New order SP-1069	طلب جديد SP-1069	₪786.25	order:SP-1069	2026-12-05 12:20:57.219238+02	2026-12-05 14:43:49.020969+02
49	1	order	Order SP-1069 delivered	انسلّم الطلب SP-1069	تم التوصيل — براء أبو حليمة	order:SP-1069	2026-12-05 12:30:48.349674+02	2026-12-05 14:43:49.020969+02
53	1	order	Order SP-1067 delivered	انسلّم الطلب SP-1067	تم التوصيل — براء أبو حليمة	order:SP-1067	2026-12-05 12:31:50.177222+02	2026-12-05 14:43:49.020969+02
56	1	order	New order SP-1070	طلب جديد SP-1070	₪165	order:SP-1070	2026-12-05 12:47:59.913593+02	2026-12-05 14:43:49.020969+02
58	6	order	New order SP-1071	طلب جديد SP-1071	ألوكاسيا بلاك فيلفت، فيلوديندرون بينك برنسس	order:SP-1071	2026-12-06 15:30:34.059216+02	\N
59	1	order	New order SP-1071	طلب جديد SP-1071	₪340	order:SP-1071	2026-12-06 15:30:34.059216+02	\N
41	7	order	New order SP-1069	طلب جديد SP-1069	زاميا (ZZ)، مونستيرا ألبو (مبرقشة)، أنثوريوم كريستالينوم، مقص تقليم	order:SP-1069	2026-12-05 12:20:57.219238+02	2026-12-06 15:38:15.088521+02
46	7	delivery	Courier picked up SP-1069	المندوب استلم الطلب SP-1069	طلع للزبون — براء أبو حليمة	order:SP-1069	2026-12-05 12:30:16.897171+02	2026-12-06 15:38:15.088521+02
48	7	order	Order SP-1069 delivered	انسلّم الطلب SP-1069 للزبون	تم التوصيل — براء أبو حليمة	order:SP-1069	2026-12-05 12:30:48.349674+02	2026-12-06 15:38:15.088521+02
24	2	order	New order SP-1066	طلب جديد SP-1066	₪412.25	order:SP-1066	2026-12-03 15:56:30.089199+02	2026-12-06 15:41:59.370968+02
27	2	order	New order SP-1067	طلب جديد SP-1067	₪535.5	order:SP-1067	2026-12-03 16:02:48.792188+02	2026-12-06 15:41:59.370968+02
43	2	order	New order SP-1069	طلب جديد SP-1069	₪786.25	order:SP-1069	2026-12-05 12:20:57.219238+02	2026-12-06 15:41:59.370968+02
50	2	order	Order SP-1069 delivered	انسلّم الطلب SP-1069	تم التوصيل — براء أبو حليمة	order:SP-1069	2026-12-05 12:30:48.349674+02	2026-12-06 15:41:59.370968+02
54	2	order	Order SP-1067 delivered	انسلّم الطلب SP-1067	تم التوصيل — براء أبو حليمة	order:SP-1067	2026-12-05 12:31:50.177222+02	2026-12-06 15:41:59.370968+02
57	2	order	New order SP-1070	طلب جديد SP-1070	₪165	order:SP-1070	2026-12-05 12:47:59.913593+02	2026-12-06 15:41:59.370968+02
60	2	order	New order SP-1071	طلب جديد SP-1071	₪340	order:SP-1071	2026-12-06 15:30:34.059216+02	2026-12-06 15:41:59.370968+02
61	4	delivery	New delivery: SP-1071	طلب توصيل جديد: SP-1071	Nablus · فلاح · 056666666	order:SP-1071	2026-12-06 15:42:21.677547+02	\N
62	6	delivery	Courier picked up SP-1071	استلم المندوب الطلب SP-1071	في الطريق إلى العميل — براء أبو حليمة	order:SP-1071	2026-12-06 15:45:42.300217+02	\N
63	6	order	Order SP-1071 delivered	تم تسليم الطلب SP-1071 للعميل	تم التوصيل — براء أبو حليمة	order:SP-1071	2026-12-06 15:47:21.387295+02	\N
64	1	order	Order SP-1071 delivered	تم تسليم الطلب SP-1071	تم التوصيل — براء أبو حليمة	order:SP-1071	2026-12-06 15:47:21.387295+02	\N
65	2	order	Order SP-1071 delivered	تم تسليم الطلب SP-1071	تم التوصيل — براء أبو حليمة	order:SP-1071	2026-12-06 15:47:21.387295+02	\N
\.


--
-- Data for Name: order_company_ready; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.order_company_ready (order_id, company_id, ready_at) FROM stdin;
20	2	2026-12-03 15:42:30.893358+02
9	1	2026-12-03 15:58:11.640665+02
26	1	2026-12-03 16:03:32.113502+02
28	1	2026-12-05 12:25:11.187182+02
\.


--
-- Data for Name: order_items; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.order_items (order_id, product_id, name, image_asset, unit_price, quantity, id, variant_id, variant_label, unavailable_at, unavailable_note) FROM stdin;
1	snake-plant	Snake Plant	assets/images/snake_plant_laurentii.jpg	26.00	1	1	\N	\N	\N	\N
2	monstera	Monstera Deliciosa	assets/images/store_monstera.jpg	34.00	1	2	\N	\N	\N	\N
2	nordic-pot	Nordic Pot (8")	assets/images/store_nordic_pot.jpg	22.00	1	3	\N	\N	\N	\N
9	monstera	Monstera Deliciosa	assets/images/store_monstera.jpg	34.00	1	4	\N	\N	\N	\N
9	zz-plant	ZZ Plant	assets/images/store_zz_plant.jpg	28.00	1	5	\N	\N	\N	\N
10	monstera	Monstera Deliciosa	assets/images/store_monstera.jpg	34.00	1	6	\N	\N	\N	\N
10	product-d59e	نبات	/uploads/1795952917760-430e3eaa9ef8.png	15.00	1	7	\N	\N	\N	\N
11	monstera	Monstera Deliciosa	assets/images/store_monstera.jpg	34.00	1	8	\N	\N	\N	\N
11	product-d59e	نبات	/uploads/1795952917760-430e3eaa9ef8.png	15.00	1	9	\N	\N	\N	\N
12	monstera	Monstera Deliciosa	assets/images/store_monstera.jpg	34.00	1	10	\N	\N	\N	\N
12	product-d59e	نبات	/uploads/1795952917760-430e3eaa9ef8.png	15.00	1	11	\N	\N	\N	\N
17	olive-tree	Olive Tree	assets/images/olive_2.jpg	68.00	1	12	\N	\N	\N	\N
17	bird-of-paradise	Bird of Paradise	assets/images/store_bird_of_paradise.jpg	58.00	1	13	\N	\N	\N	\N
18	monstera	Monstera Deliciosa	assets/images/store_monstera.jpg	34.00	1	14	\N	\N	\N	\N
18	zz-plant	ZZ Plant	assets/images/store_zz_plant.jpg	28.00	1	15	\N	\N	\N	\N
18	peace-lily	Peace Lily	assets/images/store_peace_lily.jpg	24.00	3	16	\N	\N	\N	\N
19	peace-lily	سباثيفيلم (زنبق السلام)	assets/images/catalog/peace-lily.jpg	40.00	3	17	\N	\N	\N	\N
20	tool-pruning-shears	مقص تقليم	assets/images/catalog/tool-pruning-shears.jpg	45.00	1	18	\N	\N	\N	\N
21	alocasia-black-velvet	ألوكاسيا بلاك فيلفت	assets/images/catalog/alocasia-black-velvet.jpg	180.00	1	19	\N	\N	\N	\N
21	fig-khdari	تين خضاري	assets/images/catalog/fig-khdari.jpg	30.00	1	20	\N	\N	\N	\N
21	prickly-pear	صبر (تين شوكي)	assets/images/catalog/prickly-pear.jpg	25.00	2	21	\N	\N	\N	\N
25	monstera-albo	مونستيرا ألبو (مبرقشة)	assets/images/catalog/monstera-albo.jpg	450.00	1	28	\N	\N	\N	\N
25	apricot-mestkawi	مشمش مستكاوي	assets/images/catalog/apricot-mestkawi.jpg	35.00	1	29	\N	\N	\N	\N
26	monstera-albo	مونستيرا ألبو (مبرقشة)	assets/images/catalog/monstera-albo.jpg	450.00	1	30	\N	\N	\N	\N
26	alocasia-black-velvet	ألوكاسيا بلاك فيلفت	assets/images/catalog/alocasia-black-velvet.jpg	180.00	1	31	\N	\N	\N	\N
28	monstera-albo	مونستيرا ألبو (مبرقشة)	assets/images/catalog/monstera-albo.jpg	450.00	1	33	\N	\N	\N	\N
28	anthurium-crystallinum	أنثوريوم كريستالينوم	assets/images/catalog/anthurium-crystallinum.jpg	160.00	2	34	\N	\N	\N	\N
28	zz-plant	زاميا (ZZ)	assets/images/catalog/zz-plant.jpg	55.00	2	35	\N	\N	\N	\N
28	tool-pruning-shears	مقص تقليم	assets/images/catalog/tool-pruning-shears.jpg	45.00	1	36	\N	\N	\N	\N
29	date-medjool	نخلة مجهول (فسيلة)	assets/images/catalog/date-medjool.jpg	150.00	1	37	\N	\N	\N	\N
30	philodendron-pink-princess	فيلوديندرون بينك برنسس	assets/images/catalog/philodendron-pink-princess.jpg	220.00	1	38	\N	\N	\N	\N
30	alocasia-black-velvet	ألوكاسيا بلاك فيلفت	assets/images/catalog/alocasia-black-velvet.jpg	180.00	1	39	\N	\N	\N	\N
\.


--
-- Data for Name: orders; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.orders (id, code, customer_id, status, payment, ship_label, ship_city, ship_street, ship_phone, ship_lat, ship_lng, delivery_fee, discount, coupon_code, courier_id, created_at, picked_up_at, delivered_at) FROM stdin;
2	SP-1041	9	delivered	cash_on_delivery	Home	Nablus	Rafidia St. 14	+970 59 123 4567	32.2262	35.2381	0.00	0.00	\N	4	2026-11-20 10:01:03.0399+02	2026-11-21 10:01:03.0399+02	2026-11-21 10:01:03.0399+02
11	SP-1052	21	cancelled	cash_on_delivery	البيت	Nablus	نابلس	0594556827	32.22096553406379	35.24780382380022	5.00	0.00	\N	\N	2026-11-30 08:49:52.549048+02	\N	\N
1	SP-1042	9	delivered	cash_on_delivery	Home	Nablus	Rafidia St. 14	+970 59 123 4567	32.2262	35.2381	5.00	0.00	\N	4	2026-11-28 10:01:03.0399+02	2026-11-29 08:01:03.0399+02	2026-11-30 08:51:13.862018+02
25	SP-1066	9	cancelled	card_on_delivery	Home	Nablus	Rafidia St. 14	+970 59 123 4567	32.2262	35.2381	0.00	72.75	BALCONY15	\N	2026-12-03 15:56:30.089199+02	\N	\N
12	SP-1053	21	cancelled	cash_on_delivery	البيت	Nablus	نابلس	0594556827	32.22096553406379	35.24780382380022	5.00	0.00	\N	\N	2026-11-30 08:54:48.711586+02	\N	\N
10	SP-1051	21	delivered	cash_on_delivery	البيت	Nablus	نابلس	0594556827	32.22096553406379	35.24780382380022	5.00	0.00	\N	4	2026-11-30 08:47:37.94209+02	2026-11-30 08:51:24.069315+02	2026-11-30 09:18:35.860748+02
9	SP-1050	9	processing	cash_on_delivery	Home	Nablus	Rafidia St. 14	+970 59 123 4567	32.2262	35.2381	0.00	0.00	\N	\N	2026-11-29 12:14:07.796413+02	\N	\N
17	SP-1058	25	processing	cash_on_delivery	البيت	Nablus	شارع عمان	0555555555	32.229080464439896	35.250863054664975	0.00	18.90	BALCONY15	\N	2026-11-30 11:34:57.37295+02	\N	\N
18	SP-1059	9	delivered	cash_on_delivery	Home	Nablus	Rafidia St. 14	+970 59 123 4567	32.2262	35.2381	0.00	20.10	BALCONY15	4	2026-11-30 11:38:01.288558+02	2026-11-30 11:40:39.209351+02	2026-11-30 11:40:49.032655+02
19	SP-1060	9	cancelled	cash_on_delivery	Home	Nablus	Rafidia St. 14	+970 59 123 4567	32.2262	35.2381	15.00	12.00	OLIVE10	\N	2026-11-30 16:21:57.808458+02	\N	\N
20	SP-1061	9	processing	cash_on_delivery	Home	Nablus	Rafidia St. 14	+970 59 123 4567	32.2262	35.2381	15.00	0.00	\N	\N	2026-12-01 12:51:31.442141+02	\N	\N
21	SP-1062	9	delivered	cash_on_delivery	Work	Ramallah	Al-Irsal St., Building 3	+970 59 123 4567	31.9073	35.2069	0.00	39.00	BALCONY15	5	2026-12-01 14:44:47.511616+02	2026-12-01 14:58:04.332711+02	2026-12-01 14:58:43.302357+02
28	SP-1069	39	delivered	cash_on_delivery	البيت	Nablus	شارع المياه	970594556827	32.227181523705994	35.29989379262145	0.00	138.75	BALCONY15	4	2026-12-05 12:20:57.219238+02	2026-12-05 12:30:16.897171+02	2026-12-05 12:30:48.349674+02
26	SP-1067	9	delivered	cash_on_delivery	Home	Nablus	Rafidia St. 14	+970 59 123 4567	32.2262	35.2381	0.00	94.50	BALCONY15	4	2026-12-03 16:02:48.792188+02	2026-12-05 12:31:47.966858+02	2026-12-05 12:31:50.177222+02
29	SP-1070	39	processing	card_on_delivery	البيت	Nablus	شارع المياه	970594556827	32.227181523705994	35.29989379262145	15.00	0.00	\N	\N	2026-12-05 12:47:59.913593+02	\N	\N
30	SP-1071	42	delivered	cash_on_delivery	المنزل	Nablus	فلاح	056666666	32.22757318421873	35.29942076681993	0.00	60.00	BALCONY15	4	2026-12-06 15:30:34.059216+02	2026-12-06 15:45:42.300217+02	2026-12-06 15:47:21.387295+02
\.


--
-- Data for Name: password_resets; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.password_resets (id, user_id, code_hash, expires_at, used_at, attempts) FROM stdin;
2	21	$2a$10$XZOyk.A26e707rA6LUYsAuKOBaQjoBrawP42KdUfwRZcSFkVLUCd2	2026-11-29 13:49:35.300369+02	2026-11-29 13:40:16.273675+02	0
3	21	$2a$10$uEZ6Kvu6SfxiUJSh4p7f7eyiyGW2/dKWUbrtKtyc9lZpeLLkKolQW	2026-11-30 08:55:16.706103+02	2026-11-30 08:45:39.164078+02	0
6	30	$2a$10$wY.dIZH/9JXLznA.tspZt./zYs5QffOafB2OY8uWQjF9LbkvgLwpi	2026-12-05 10:06:04.611123+02	2026-12-05 10:00:56.655073+02	0
7	30	$2a$10$LjMldJaM01VVXM.n5.szK.YiGDp2/tVMDF0d57BOyxWa191J3y88i	2026-12-05 10:10:56.76006+02	\N	0
8	31	$2a$10$3c7N5jU6inP.Jk83BqoCPemu/q7FaWr/ODizLkcdiZjMJB9ns8Qo2	2026-12-05 10:14:51.262419+02	2026-12-05 10:05:37.571067+02	0
9	31	$2a$10$3galYds2Gt2ehl3fybvZcu/OgrSKPPpBdOtiLuYAkvDgaW22uOqZO	2026-12-05 11:09:13.502328+02	2026-12-05 11:00:15.058403+02	0
10	39	$2a$10$khkyBkup6PTzRoh86Iije.mMf/d3QKY.HJvt758SELHb3Q.bE.9WK	2026-12-06 13:49:39.690191+02	2026-12-06 13:41:23.294891+02	0
11	39	$2a$10$wDJq4N9HIVrUeYIV6sMvp.OztUMY9ZcabGh6jlDqOFanAYS7sT7XG	2026-12-06 13:51:23.413532+02	2026-12-06 13:42:29.474141+02	0
12	39	$2a$10$rbuG9b17tkW.vsSwUbYP5e1ILiJsDFr/c0zQv5HZqmJPk5Ph0blFe	2026-12-06 13:52:29.597809+02	\N	0
13	31	$2a$10$Wk8hN1EEHN7BKtH/38hubOzjfRdzHNMetjhytKJrvo8Zm/op/PKCq	2026-12-06 13:54:36.167667+02	2026-12-06 13:45:07.362817+02	0
14	6	$2a$10$lG8bcEyo/TMpDF71wn1o1e9GQpX6..fU9h50XEnojq2aiqa9vO38m	2026-12-06 13:56:15.290748+02	\N	1
15	42	$2a$10$FTKlw2ObUs7abvpxda.UY.KkuWmJ4sPKpaTQgTx5zbeNU7AZzHV32	2026-12-06 15:37:24.394266+02	2026-12-06 15:28:56.603518+02	0
\.


--
-- Data for Name: plant_checkups; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.plant_checkups (id, user_id, plant_id, image_path, healthy, confidence, summary, diseases, created_at) FROM stdin;
\.


--
-- Data for Name: post_comments; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.post_comments (id, post_id, user_id, body, created_at) FROM stdin;
\.


--
-- Data for Name: post_likes; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.post_likes (post_id, user_id, created_at) FROM stdin;
3	9	2026-12-01 09:30:08.036372+02
8	7	2026-12-03 15:23:39.425335+02
\.


--
-- Data for Name: posts; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.posts (id, user_id, company_id, body, image_url, created_at) FROM stdin;
3	7	2	وصلت كمية جديدة من أمكوسترين 6% EDDHA! بيساعد على امتصاص العناصر الغذائية وبيدعم نمو الجذور. خدمة التوصيل متوفرة.	assets/images/catalog/amcostrin.jpg	2026-11-30 11:31:11.299252+02
4	26	7	رووت كونديشينر… انطلاقة قوية تبدأ من الجذور! للشتلات الجديدة بعد الزراعة.	assets/images/catalog/root-conditioner.jpg	2026-11-29 20:31:11.303176+02
5	27	4	منشار التقليم FELCO 611، الخيار المثالي لتقليم الزيتون والأشجار المثمرة بتصميم مريح وجودة سويسرية.	assets/images/catalog/felco-611.jpg	2026-11-29 10:31:11.303659+02
6	6	1	قبل المنخفض… جهّزوا أرضكم وازرعوا الخير! هالفترة من أنسب الأوقات لزراعة الأشتال والبذور الشتوية.	assets/images/catalog/hanging-plant.jpg	2026-11-28 20:31:11.304241+02
7	3	\N	نصيحة الأسبوع: بعد قطف الزيتون رشّوا الشجر بالنحاس (مثل كوسايد) عشان تحموه من عين الطاووس بالشتا، وقلّموا الأغصان اليابسة قبل ما يشتد البرد.	\N	2026-11-30 06:31:11.304657+02
8	7	2	صباح الخير	\N	2026-12-03 11:58:51.187303+02
9	7	2	اشتال زيتون	/uploads/1796564427230-6a95c6574fd1.png	2026-12-06 15:40:27.261171+02
\.


--
-- Data for Name: product_categories; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.product_categories (product_id, category) FROM stdin;
olive-nabali-baladi	outdoor
olive-nabali-baladi	trees
olive-nabali-mohassan	outdoor
bird-of-paradise	indoor
bird-of-paradise	outdoor
olive-nabali-mohassan	trees
olive-souri	outdoor
olive-souri	trees
olive-mature	outdoor
olive-mature	trees
fig-khdari	outdoor
succulent	indoor
succulent	succulents
succulent	petFriendly
calathea-orbifolia	indoor
calathea-orbifolia	petFriendly
olive-tree	outdoor
nordic-pot	ceramics
fig-khdari	trees
fig-swadi	outdoor
fig-swadi	trees
fig-mwazi	outdoor
fig-mwazi	trees
prickly-pear	outdoor
neem-spray	treatments
copper-fungicide	treatments
sulfur-powder	treatments
insecticidal-soap	treatments
sticky-traps	treatments
liquid-fertilizer	treatments
iron-chelate	treatments
root-rescue	treatments
prickly-pear	trees
prickly-pear	succulents
lemon-baladi	outdoor
lemon-baladi	trees
pomegranate	outdoor
pomegranate	trees
grape-dabouki	outdoor
grape-dabouki	trees
apricot-mestkawi	outdoor
apricot-mestkawi	trees
almond	outdoor
almond	trees
date-medjool	outdoor
date-medjool	trees
herb-zaatar	outdoor
herb-zaatar	petFriendly
herb-maramia	outdoor
herb-maramia	petFriendly
herb-naana	outdoor
herb-naana	petFriendly
herb-rosemary	outdoor
herb-rosemary	petFriendly
herb-basil	outdoor
herb-basil	petFriendly
monstera	indoor
snake-plant	indoor
snake-plant	lowLight
snake-plant	airPurifying
zz-plant	indoor
zz-plant	lowLight
peace-lily	indoor
peace-lily	lowLight
peace-lily	airPurifying
pothos	indoor
pothos	lowLight
pothos	airPurifying
spider-plant	indoor
spider-plant	petFriendly
spider-plant	airPurifying
aloe-vera	indoor
aloe-vera	succulents
echeveria	succulents
echeveria	petFriendly
alocasia-black-velvet	indoor
alocasia-black-velvet	rare
monstera-albo	indoor
monstera-albo	rare
philodendron-pink-princess	indoor
philodendron-pink-princess	rare
anthurium-crystallinum	indoor
anthurium-crystallinum	rare
seeds-tomato-baladi	seeds
seeds-faqous	seeds
seeds-kousa	seeds
seeds-bamia	seeds
seeds-jadou3i	seeds
seeds-mloukhia	seeds
seeds-pepper	seeds
seeds-zaatar	seeds
pot-hebron-small	ceramics
pot-hebron-large	ceramics
pot-hebron-painted	ceramics
pot-jarra	ceramics
pot-plastic	ceramics
planter-balcony	ceramics
grow-bags	ceramics
tool-pruning-shears	tools
tool-loppers	tools
tool-pruning-saw	tools
tool-tooriyeh	tools
tool-trowel	tools
tool-backpack-sprayer	tools
tool-olive-net	tools
tool-olive-comb	tools
tool-olive-ladder	tools
tool-sacks	tools
tool-watering-can	tools
tool-hose	tools
irr-drip-kit	tools
irr-drip-pipe	tools
irr-timer	tools
irr-filter	tools
kocide-2000	treatments
thiovit-jet	treatments
topas-100	treatments
score-250	treatments
ridomil-gold	treatments
tracer-spinosad	treatments
dipel-bt	treatments
neemazal	treatments
summer-oil	treatments
potassium-soap	treatments
yellow-traps	treatments
olive-fly-traps	treatments
brandt-saf-t-side	treatments
brandt-sesamin	treatments
brandt-biomaster	fertilizers
tool-gloves	tools
product-a637	indoor
carial-flex	treatments
root-conditioner	fertilizers
seeds-balta	seeds
seeds-kiroy	seeds
seeds-melon-power	seeds
felco-7	tools
seeds-kousa-lama	seeds
seeds-spinach-greenshine	seeds
maxi-grow-excel	fertilizers
amco-calcipore	fertilizers
humic-up	fertilizers
humic-plus	fertilizers
pandora-sprayer	tools
peperomia	indoor
peperomia	petFriendly
hanging-plant	outdoor
hanging-plant	indoor
cactus-dutch	succulents
seedling-cabbage	outdoor
seedling-cauliflower	outdoor
seedling-lettuce	outdoor
actigard	treatments
seeds-black-beauty	seeds
alga-600	fertilizers
agri-fer	fertilizers
felco-611	tools
miticide	treatments
floramite	treatments
seeds-pea-kelvedon	seeds
amcostrin	fertilizers
product-9129	outdoor
product-9129	petFriendly
complesal-ascofol	fertilizers
multi-powder	fertilizers
pastel-13-13-13	fertilizers
apple	outdoor
apple	trees
guava	outdoor
guava	trees
raspberry	outdoor
raspberry	trees
leili-2000	fertilizers
proplant	treatments
fortik-40	fertilizers
biofish-412	fertilizers
switch-softguard	treatments
glyphosate-360	treatments
confidor-350	treatments
phosphoric-acid	fertilizers
seeds-italian-veg	seeds
compost-organic	fertilizers
manure-baladi	fertilizers
npk-20-20-20	fertilizers
urea-46	fertilizers
sequestrene-138	fertilizers
bortrac-boron	fertilizers
humic-acid	fertilizers
osmocote	fertilizers
\.


--
-- Data for Name: product_offers; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.product_offers (id, company_id, product_id, percent, starts_at, ends_at, note, status, admin_note, created_at, decided_at) FROM stdin;
3	2	amcostrin	10	2026-12-03	2026-12-09		approved	\N	2026-12-03 11:40:24.153759+02	2026-12-03 11:41:31.602014+02
4	2	tool-gloves	15	2026-12-06	2026-12-12		pending	\N	2026-12-06 13:49:37.558913+02	\N
5	2	pastel-13-13-13	5	2026-12-06	2026-12-12		pending	\N	2026-12-06 15:39:52.683055+02	\N
\.


--
-- Data for Name: product_questions; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.product_questions (id, product_id, user_id, body, created_at, answer, answered_by, answered_at) FROM stdin;
3	anthurium-crystallinum	39	هل بتعيش على البلكونه؟	2026-12-05 12:17:10.974944+02	نعم بتعيش	6	2026-12-05 12:24:47.488274+02
\.


--
-- Data for Name: product_reviews; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.product_reviews (id, product_id, user_id, stars, body, created_at, edited_at, reply_body, replied_at) FROM stdin;
13	peace-lily	9	2	النبات مرتب	2026-11-30 11:37:40.649374+02	\N	\N	\N
14	monstera-albo	9	2	ما شاء الله نبات جميل	2026-12-03 15:18:57.191785+02	\N	\N	\N
15	anthurium-crystallinum	39	4	كم حجمها ؟	2026-12-05 12:16:46.900585+02	\N	مزروعه لطوباره 20 لتر	2026-12-05 12:24:37.808238+02
\.


--
-- Data for Name: product_variants; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.product_variants (id, product_id, label, price, stock, sort, archived) FROM stdin;
1	product-a637	5 لتر	50.00	10	0	f
2	product-a637	10 لتر	70.00	5	1	f
\.


--
-- Data for Name: products; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.products (id, company_id, name, description_en, description_ar, image_asset, model_asset, price, old_price, badge_label, stock, approved, light, water_every_days, difficulty, pet_safe, created_at, treats, name_ar, archived) FROM stdin;
monstera-albo	1	Monstera Albo (variegated)	Every leaf has its own white marbling: one of the rarest houseplants.	كل ورقة إلها رسمة أبيض مختلفة، من أندر النباتات الداخلية.	assets/images/catalog/monstera-albo.jpg	\N	450.00	\N	Rare	1	t	indirect	7	expert	f	2026-11-30 13:29:19.04005+02	{}	مونستيرا ألبو (مبرقشة)	f
fig-mwazi	1	Mwazi fig	An old Palestinian variety with large purple fruit.	صنف فلسطيني قديم، ثمره كبير ولونه بنفسجي.	icon:tree	\N	30.00	\N	Heritage	25	f	bright	7	easy	t	2026-11-30 13:29:19.04005+02	{}	تين موازي	t
anthurium-crystallinum	1	Anthurium crystallinum	Velvety heart leaves with glowing white veins.	أوراق قلبية مخملية بعروق بيضا بتلمع.	assets/images/catalog/anthurium-crystallinum.jpg	\N	160.00	\N	Rare	2	t	indirect	5	expert	f	2026-11-30 13:29:19.04005+02	{}	أنثوريوم كريستالينوم	f
lemon-baladi	1	Baladi lemon	Juicy local lemon that fruits more than once a year.	ليمون بلدي عصيري، بيحمل أكثر من مرة بالسنة.	assets/images/catalog/lemon-baladi.jpg	\N	45.00	\N	Baladi	30	t	bright	4	moderate	t	2026-11-30 13:29:19.04005+02	{}	ليمون بلدي	f
pomegranate	1	Pomegranate	Red sweet-sour pomegranate that handles heat and dry spells.	رمان أحمر حامض-حلو، بيتحمّل الحر والعطش.	assets/images/catalog/pomegranate.jpg	\N	35.00	\N	Fruit	30	t	bright	7	easy	t	2026-11-30 13:29:19.04005+02	{}	رمان	f
monstera	1	Monstera deliciosa	Big split leaves; an easy, fast-growing houseplant.	نبتة داخلية بأوراق كبيرة مشقوقة، سهلة وسريعة النمو.	icon:plant	\N	65.00	80.00	Best seller	20	f	indirect	7	easy	f	2026-11-29 10:01:03.0399+02	{}	مونستيرا ديليسيوسا	t
snake-plant	1	Snake plant	Lives in low light with little water and cleans the air.	بتعيش بضو قليل وسقاية قليلة، وبتنقّي الهوا.	assets/images/catalog/snake-plant.jpg	\N	45.00	\N	Easy care	25	t	low	14	easy	f	2026-11-29 10:01:03.0399+02	{}	سانسيفيريا (لسان الحما)	f
prickly-pear	1	Prickly pear (sabr)	A symbol of steadfastness on our land: needs almost no water, fruits in late summer.	رمز الصمود بأرضنا، ما بدّه مي تقريباً وثمره بيطلع آخر الصيف.	assets/images/catalog/prickly-pear.jpg	\N	25.00	\N	Sumud	38	t	bright	21	easy	f	2026-11-30 13:29:19.04005+02	{}	صبر (تين شوكي)	f
peace-lily	1	Peace lily	White blooms, air-cleaning, and it droops when thirsty.	زهر أبيض ونبتة بتنقّي الهوا، بتحكيلك إمتى عطشانة.	assets/images/catalog/peace-lily.jpg	\N	40.00	\N	Air purifying	25	t	medium	5	easy	f	2026-11-29 10:01:03.0399+02	{}	سباثيفيلم (زنبق السلام)	f
fig-swadi	1	Swadi fig	A dark honey-sweet fig, for eating fresh or drying.	تين أسود عسلي، بيصلح للأكل والتجفيف.	assets/images/catalog/fig-swadi.jpg	\N	30.00	\N	Baladi	35	t	bright	7	easy	t	2026-11-30 13:29:19.04005+02	{}	تين سوادي	f
pothos	1	Golden pothos	An easy trailing plant for shelves and any corner.	متسلقة سهلة، بتنزل من الرفوف وبتعيش بأي زاوية.	assets/images/catalog/pothos.jpg	\N	25.00	\N	Easy care	30	t	medium	7	easy	f	2026-11-30 13:29:19.04005+02	{}	بوتس ذهبي	f
spider-plant	1	Spider plant	Cat-safe, and it gives little plantlets to grow on.	آمنة للقطط، وبتعطي نبتات صغيرة بتقدر تزرعها.	assets/images/catalog/spider-plant.jpg	\N	20.00	\N	Pet safe	30	t	indirect	5	easy	t	2026-11-30 13:29:19.04005+02	{}	كلوروفيتوم (نبتة العنكبوت)	f
aloe-vera	1	Aloe vera	A medicinal succulent whose gel soothes burns and skin.	عصاريّة طبية، جلها للحروق والبشرة.	icon:plant	\N	20.00	\N	Succulent	30	f	bright	14	easy	f	2026-11-30 13:29:19.04005+02	{}	ألوفيرا (صبّار الجروح)	t
echeveria	1	Echeveria	A rosette succulent, lovely on a desk.	عصاريّة على شكل وردة، حلوة للمكتب.	assets/images/catalog/echeveria.jpg	\N	15.00	\N	Succulent	40	t	bright	14	easy	t	2026-11-30 13:29:19.04005+02	{}	إشيفيريا	f
tool-hose	2	Garden hose 20 m	A flexible hose with a spray nozzle.	خرطوم مرن مع رشاش.	assets/images/catalog/tool-hose.jpg	\N	55.00	\N	Tools	30	t	\N	\N	\N	\N	2026-11-30 13:29:19.04005+02	{}	خرطوم مي 20 متر	f
tool-gloves	2	كفوف زراعة	Comfortable, thorn-proof gloves.	كفوف مريحة ضد الشوك.	assets/images/catalog/tool-gloves.jpg	\N	12.00	\N	Tools	80	t	\N	\N	\N	\N	2026-11-30 13:29:19.04005+02	{}	كفوف زراعة	f
seeds-tomato-baladi	4	Baladi tomato seeds	Old local tomato, real taste. 50 seeds.	بندورة بلدية بطعمها الأصلي، 50 بذرة.	assets/images/catalog/seeds-tomato-baladi.jpg	\N	8.00	\N	Seeds	100	t	\N	\N	\N	\N	2026-11-30 13:29:19.04005+02	{}	بذور بندورة بلدية	f
philodendron-pink-princess	1	Philodendron Pink Princess	Dark leaves splashed with pink; much sought after.	أوراق غامقة عليها بقع زهرية، مطلوبة كثير.	assets/images/catalog/philodendron-pink-princess.jpg	\N	220.00	\N	Rare	3	t	indirect	7	moderate	f	2026-11-30 13:29:19.04005+02	{}	فيلوديندرون بينك برنسس	f
zz-plant	1	ZZ plant	Glossy leaves that forgive neglect and low light.	أوراق لامعة، بتتحمّل الإهمال والضو القليل.	assets/images/catalog/zz-plant.jpg	\N	55.00	\N	Easy care	18	t	low	14	easy	f	2026-11-29 10:01:03.0399+02	{}	زاميا (ZZ)	f
alocasia-black-velvet	1	Alocasia Black Velvet	Velvety black leaves with silver veins; rare and humidity-loving.	أوراق مخملية سودا بعروق فضية، نادرة وبدها رطوبة.	assets/images/catalog/alocasia-black-velvet.jpg	\N	180.00	\N	Rare	2	t	indirect	7	expert	f	2026-11-30 13:29:19.04005+02	{}	ألوكاسيا بلاك فيلفت	f
olive-nabali-baladi	1	Nabali Baladi olive	Palestine's best-known olive: drought-hardy with excellent oil. A two-year-old sapling.	أشهر صنف زيتون بفلسطين، بيتحمّل العطش وزيته ممتاز. شتلة عمر سنتين جاهزة للزراعة.	icon:tree	\N	35.00	\N	Baladi	60	f	bright	14	easy	t	2026-11-30 13:29:19.04005+02	{}	زيتون نبالي بلدي	t
olive-nabali-mohassan	1	Improved Nabali olive	An improved Nabali that bears early and more: good for oil and pickling.	نبالي محسّن بيحمل بدري وإنتاجه أعلى، مناسب للزيت والكبيس.	icon:tree	\N	40.00	50.00	Popular	45	f	bright	14	easy	t	2026-11-30 13:29:19.04005+02	{}	زيتون نبالي محسّن	t
olive-souri	1	Souri olive	An old northern variety: small fruit, rich slightly bitter oil.	صنف أصيل من شمال فلسطين، حبه صغير وزيته غني ومرّ خفيف.	icon:tree	\N	40.00	\N	Heritage	30	f	bright	14	easy	t	2026-11-30 13:29:19.04005+02	{}	زيتون سوري	t
olive-mature	1	Mature garden olive (15 yrs)	A big ready olive tree that gives shade and fruit from year one. Loading included.	شجرة زيتون كبيرة جاهزة، بتعطي ظل وحب من أول سنة. السعر بيشمل التحميل.	assets/images/catalog/olive-mature.jpg	\N	900.00	\N	Statement	4	t	bright	21	easy	t	2026-11-30 13:29:19.04005+02	{}	زيتونة معمّرة للحديقة (15 سنة)	f
seeds-faqous	4	Baladi faqous seeds	Local snake cucumber for summer. 30 seeds.	الفقوس البلدي للصيف، 30 بذرة.	assets/images/catalog/seeds-faqous.jpg	\N	10.00	\N	Seeds	100	t	\N	\N	\N	\N	2026-11-30 13:29:19.04005+02	{}	بذور فقوس بلدي	f
seeds-kousa	4	Baladi zucchini seeds	Zucchini for stuffing. 25 seeds.	كوسا للمحاشي، 25 بذرة.	assets/images/catalog/seeds-kousa.jpg	\N	8.00	\N	Seeds	100	t	\N	\N	\N	\N	2026-11-30 13:29:19.04005+02	{}	بذور كوسا بلدية	f
seeds-bamia	4	Baladi okra seeds	Small tender okra. 40 seeds.	بامية صغيرة طرية، 40 بذرة.	icon:seed	\N	8.00	\N	Seeds	100	f	\N	\N	\N	\N	2026-11-30 13:29:19.04005+02	{}	بذور بامية بلدية	t
seeds-jadou3i	4	Jadou'i watermelon seeds	Jenin's famous watermelon. 20 seeds.	بطيخ جنين المشهور، 20 بذرة.	assets/images/catalog/seeds-jadou3i.jpg	\N	12.00	\N	Seeds	100	t	\N	\N	\N	\N	2026-11-30 13:29:19.04005+02	{}	بذور بطيخ جدوعي	f
seeds-mloukhia	4	Mloukhia seeds	Jute mallow for cooking. 10 g.	ملوخية خضرا للطبيخ، 10 غرام.	assets/images/catalog/seeds-mloukhia.jpg	\N	6.00	\N	Seeds	100	t	\N	\N	\N	\N	2026-11-30 13:29:19.04005+02	{}	بذور ملوخية	f
seeds-pepper	4	Hot pepper seeds	Local hot pepper. 40 seeds.	فلفل حار بلدي، 40 بذرة.	assets/images/catalog/seeds-pepper.jpg	\N	8.00	\N	Seeds	100	t	\N	\N	\N	\N	2026-11-30 13:29:19.04005+02	{}	بذور فلفل حار	f
seeds-zaatar	4	Za'atar seeds	Grow your own za'atar. 1 g.	ازرع زعترك من البذر، 1 غرام.	assets/images/catalog/seeds-zaatar.jpg	\N	12.00	\N	Seeds	100	t	\N	\N	\N	\N	2026-11-30 13:29:19.04005+02	{}	بذور زعتر بلدي	f
pot-hebron-small	1	Hebron clay pot, small (15 cm)	Red clay made in Hebron; breathes and protects roots.	فخار أحمر مشغول بالخليل، بيتنفّس وبيحمي الجذور.	icon:pot	\N	15.00	\N	Pots	60	f	\N	\N	\N	\N	2026-11-30 13:29:19.04005+02	{}	قوار فخار خليلي صغير (15 سم)	t
pot-hebron-large	1	Hebron clay pot, large (35 cm)	For small trees and a balcony lemon.	للأشجار الصغيرة والليمون بالبلكونة.	assets/images/catalog/pot-hebron-large.jpg	\N	45.00	\N	Pots	30	t	\N	\N	\N	\N	2026-11-30 13:29:19.04005+02	{}	قوار فخار خليلي كبير (35 سم)	f
pot-hebron-painted	1	Painted Hebron ceramic pot	Hand-painted with the blue Hebron patterns.	خزف مرسوم باليد بالرسومات الخليلية الزرقا.	icon:pot	\N	60.00	75.00	Pots	20	f	\N	\N	\N	\N	2026-11-30 13:29:19.04005+02	{}	قوار خزف خليلي مزخرف	t
pot-jarra	1	Clay jar (decor)	A traditional clay jar for a garden corner.	جرّة فخار تقليدية لزاوية الحديقة.	icon:pot	\N	70.00	\N	Pots	15	f	\N	\N	\N	\N	2026-11-30 13:29:19.04005+02	{}	جرّة فخار للزينة	t
pot-plastic	1	Plastic pot with saucer (25 cm)	Light and cheap, for seedlings.	خفيف ورخيص للشتلات.	icon:pot	\N	8.00	\N	Pots	100	f	\N	\N	\N	\N	2026-11-30 13:29:19.04005+02	{}	قوار بلاستيك مع صحن (25 سم)	t
planter-balcony	1	Balcony planter (60 cm)	For herbs and flowers on the ledge.	للأعشاب والزهور على الشباك.	icon:pot	\N	25.00	\N	Pots	40	f	\N	\N	\N	\N	2026-11-30 13:29:19.04005+02	{}	حوض زراعة للبلكونة (60 سم)	t
grow-bags	1	Fabric grow bags (3)	For rooftop tomatoes and potatoes.	للبندورة والبطاطا على السطح.	icon:pot	\N	20.00	\N	Pots	50	f	\N	\N	\N	\N	2026-11-30 13:29:19.04005+02	{}	أكياس زراعة قماش (3 حبات)	t
product-9129	1	بتونية		نبتة زينة	/uploads/1796474460760-a3612617e26b.png	\N	10.00	\N	New	10	t	bright	2	easy	t	2026-12-05 14:41:00.816183+02	{}	\N	f
tool-loppers	2	Loppers	For thick olive and fig branches.	للأغصان الغليظة بالزيتون والتين.	assets/images/catalog/tool-loppers.jpg	\N	85.00	\N	Tools	20	t	\N	\N	\N	\N	2026-11-30 13:29:19.04005+02	{}	مقص تقليم طويل	f
tool-pruning-saw	2	Pruning saw	A folding saw for pruning olives.	منشار قابل للطي لتقليم الزيتون.	assets/images/catalog/tool-pruning-saw.jpg	\N	55.00	\N	Tools	25	t	\N	\N	\N	\N	2026-11-30 13:29:19.04005+02	{}	منشار تقليم يدوي	f
tool-trowel	2	Hand trowel	For planting in pots and beds.	للزراعة بالقواوير والأحواض.	assets/images/catalog/tool-trowel.jpg	\N	18.00	\N	Tools	50	t	\N	\N	\N	\N	2026-11-30 13:29:19.04005+02	{}	كريك يدوي	f
tool-backpack-sprayer	2	Backpack sprayer 16 L	For spraying treatments and foliar feeds.	لرش الأدوية والأسمدة الورقية.	icon:tool	\N	160.00	\N	Tools	15	f	\N	\N	\N	\N	2026-11-30 13:29:19.04005+02	{}	رشاش ظهري 16 لتر	t
tool-olive-net	2	Olive harvest net (6x8 m)	A strong net under the tree at harvest.	مفرش قوي تحت الشجرة وقت القطف.	icon:tool	\N	60.00	\N	Tools	40	f	\N	\N	\N	\N	2026-11-30 13:29:19.04005+02	{}	مفرش قطف زيتون (6×8 م)	t
tool-olive-comb	2	Olive picking rake	A plastic rake for quick picking.	مشط بلاستيك للقطف السريع.	icon:tool	\N	10.00	\N	Tools	80	f	\N	\N	\N	\N	2026-11-30 13:29:19.04005+02	{}	مشط قطف زيتون	t
tool-olive-ladder	2	Aluminium picking ladder (3 m)	A light three-leg ladder for sloped ground.	سلم خفيف بثلاث أرجل للأرض المايلة.	icon:tool	\N	280.00	\N	Tools	8	f	\N	\N	\N	\N	2026-11-30 13:29:19.04005+02	{}	سلم ألمنيوم للقطف (3 م)	t
tool-sacks	2	Jute olive sacks (10)	For taking olives to the press.	لنقل الزيتون للمعصرة.	icon:tool	\N	25.00	\N	Tools	60	f	\N	\N	\N	\N	2026-11-30 13:29:19.04005+02	{}	شوالات خيش للزيتون (10)	t
tool-watering-can	2	Watering can (10 L)	Gentle watering for seedlings.	للسقاية الناعمة للشتلات.	icon:tool	\N	25.00	\N	Tools	40	f	\N	\N	\N	\N	2026-11-30 13:29:19.04005+02	{}	مرش مي (10 لتر)	t
irr-drip-kit	2	Garden drip kit (20 trees)	16 mm pipe, drippers and fittings; saves water for olives and trees.	خرطوم 16 مم ونقاطات ووصلات، بيوفّر المي للزيتون والشجر.	icon:tool	\N	95.00	\N	Irrigation	20	f	\N	\N	\N	\N	2026-11-30 14:36:58.471266+02	{}	طقم ري بالتنقيط للحديقة (20 شجرة)	t
irr-drip-pipe	2	Drip line 16 mm (50 m)	Drip line with drippers every 30 cm, for vegetables.	خرطوم تنقيط بنقاطات كل 30 سم للخضار.	icon:tool	\N	60.00	\N	Irrigation	30	f	\N	\N	\N	\N	2026-11-30 14:36:58.471266+02	{}	خرطوم تنقيط 16 مم (50 م)	t
irr-timer	2	Automatic irrigation timer	Opens and closes the water on its own, on your schedule.	بتفتح وبتسكّر المي لحالها بالمواعيد اللي بتحددها.	icon:tool	\N	120.00	\N	Irrigation	15	f	\N	\N	\N	\N	2026-11-30 14:36:58.471266+02	{}	ساعة ري أوتوماتيكية	t
irr-filter	2	Irrigation screen filter 3/4"	Keeps drippers from clogging.	بيحمي النقاطات من الانسداد.	icon:tool	\N	35.00	\N	Irrigation	25	f	\N	\N	\N	\N	2026-11-30 14:36:58.471266+02	{}	فلتر ري شبكي 3/4"	t
kocide-2000	7	Kocide 2000 (copper hydroxide)	Copper fungicide for olive peacock spot, leaf spots and blight. 250 g.	مبيد فطري نحاسي لعين الطاووس على الزيتون وبقع الأوراق واللفحة. 250 غم.	icon:spray	\N	35.00	\N	Treatment	30	f	\N	\N	\N	\N	2026-11-30 13:29:19.04005+02	{fungus,bacteria}	كوسايد 2000 (هيدروكسيد النحاس)	t
thiovit-jet	7	Thiovit Jet (micronised sulfur)	Wettable sulfur for powdery mildew on vines and vegetables. 1 kg.	كبريت قابل للبلل للبياض الدقيقي على العنب والخضار. 1 كغم.	icon:spray	\N	25.00	\N	Treatment	30	f	\N	\N	\N	\N	2026-11-30 13:29:19.04005+02	{fungus}	ثيوفيت جت (كبريت ميكروني)	t
dipel-bt	7	DiPel DF (Bacillus thuringiensis)	A biological for olive moth and caterpillars, safe for bees. 100 g.	مبيد حيوي لعثة الزيتون والديدان، آمن على النحل. 100 غم.	icon:spray	\N	45.00	\N	Treatment	30	f	\N	\N	\N	\N	2026-11-30 13:29:19.04005+02	{pests}	ديبل (باسيلس ثورينجينسيس)	t
neemazal	7	NeemAzal-T/S (neem)	Natural control of aphids, whitefly and thrips. 100 ml.	مبيد طبيعي للمن والذبابة البيضاء والتربس. 100 مل.	icon:spray	\N	60.00	\N	Treatment	30	f	\N	\N	\N	\N	2026-11-30 13:29:19.04005+02	{pests,fungus}	نيم أزال (زيت النيم)	t
summer-oil	7	Summer mineral oil	For scale insects, aphids and mites on citrus and olives. 1 L.	للحشرات القشرية والمن والعنكبوت على الحمضيات والزيتون. 1 لتر.	icon:spray	\N	35.00	\N	Treatment	30	f	\N	\N	\N	\N	2026-11-30 13:29:19.04005+02	{pests}	زيت صيفي معدني	t
potassium-soap	7	Agricultural potassium soap	Kills aphids and mealybugs on contact; herb-safe. 1 L.	بيقضي على المن والبق الدقيقي باللمس، وآمن على الأعشاب. 1 لتر.	icon:spray	\N	30.00	\N	Treatment	30	f	\N	\N	\N	\N	2026-11-30 13:29:19.04005+02	{pests}	صابون بوتاسي زراعي	t
yellow-traps	7	Yellow sticky traps (10)	For fungus gnats and whitefly around plants.	لذبابة الفطر والذبابة البيضاء حوالين النباتات.	icon:spray	\N	15.00	\N	Treatment	30	f	\N	\N	\N	\N	2026-11-30 13:29:19.04005+02	{pests}	مصائد صفراء لاصقة (10)	t
olive-fly-traps	7	Olive fly traps (5)	Baited traps to watch and cut down olive fruit fly.	مصائد بطُعم لمراقبة ذبابة ثمار الزيتون وتقليلها.	icon:spray	\N	25.00	\N	Treatment	30	f	\N	\N	\N	\N	2026-11-30 13:29:19.04005+02	{pests}	مصائد ذبابة الزيتون (5)	t
brandt-biomaster	7	BRANDT Biomaster (liquid fertilizer)	Liquid fertilizer for stronger growth and roots, for vegetables and trees. 1 L.	سماد سائل بيقوّي النمو والجذور، للخضار والأشجار. 1 لتر.	assets/images/catalog/brandt-biomaster.jpg	\N	50.00	\N	BRANDT	40	t	\N	\N	\N	\N	2026-11-30 14:32:18.290425+02	{nutrients}	بايوماستر (سماد سائل) – BRANDT	f
carial-flex	7	Carial Flex (Syngenta)	Two-way protection against downy mildew and late blight on tomatoes, potatoes and cucumbers.	حماية مزدوجة ضد البياض الزغبي واللفحة المتأخرة على البندورة والبطاطا والخيار.	icon:spray	\N	85.00	\N	Syngenta	25	f	\N	\N	\N	\N	2026-11-30 14:44:51.046385+02	{fungus}	كاريال فليكس (سينجنتا)	t
root-conditioner	7	Root Conditioner	A strong start from the roots for new seedlings.	انطلاقة قوية بتبلش من الجذور للشتلات الجديدة.	assets/images/catalog/root-conditioner.jpg	\N	55.00	\N	Roots	30	t	\N	\N	\N	\N	2026-11-30 14:44:51.046385+02	{nutrients}	رووت كونديشينر (منشّط جذور)	f
product-a637	2	زيتون		اشجار زيتون	/uploads/1796564346043-c1190fdc67bb.png	\N	50.00	\N	New	15	t	indirect	30	easy	t	2026-12-06 15:39:06.0657+02	{}	\N	f
grape-dabouki	1	Dabouki grapevine (Hebron)	Hebron's famous grape: for eating, and its leaves for stuffing.	صنف عنب الخليل المشهور، بيصلح للأكل وورقه للمحاشي.	assets/images/catalog/grape-dabouki.jpg	\N	30.00	\N	Hebron	35	t	bright	5	moderate	t	2026-11-30 13:29:19.04005+02	{}	دالية عنب دابوقي (خليلي)	f
almond	1	Almond	Blooms in February and grows in rocky ground.	لوز بيزهر بشباط وبيتحمّل الأرض الصخرية.	icon:tree	\N	35.00	\N	Fruit	25	f	bright	14	easy	t	2026-11-30 13:29:19.04005+02	{}	لوز	t
herb-zaatar	1	Za'atar plant	The real Palestinian za'atar, for oil and man'oushe.	الزعتر الفلسطيني الأصلي، للزيت والزعتر والمناقيش.	assets/images/catalog/herb-zaatar.jpg	\N	8.00	\N	Baladi	80	t	bright	7	easy	t	2026-11-30 13:29:19.04005+02	{}	زعتر بلدي (شتلة)	f
herb-maramia	1	Sage plant	Sage for tea; loves sun and little water.	ميرمية للشاي، بتحب الشمس وما بدها سقاية كثير.	icon:plant	\N	8.00	\N	Herb	80	f	bright	7	easy	t	2026-11-30 13:29:19.04005+02	{}	ميرمية (شتلة)	t
herb-naana	1	Mint plant	Mint for tea and salads; grows fast.	نعنع للشاي والسلطة، بيكبر بسرعة.	assets/images/catalog/herb-naana.jpg	\N	6.00	\N	Herb	80	t	medium	3	easy	t	2026-11-30 13:29:19.04005+02	{}	نعنع (شتلة)	f
herb-rosemary	1	Rosemary	An evergreen fragrant herb for the garden.	نبتة عطرية دائمة الخضرة، ريحتها حلوة بالحديقة.	assets/images/catalog/herb-rosemary.jpg	\N	10.00	\N	Herb	50	t	bright	10	easy	t	2026-11-30 13:29:19.04005+02	{}	حصالبان (إكليل الجبل)	f
herb-basil	1	Basil	Basil for the kitchen and the windowsill; likes warmth.	ريحان للمطبخ والشباك، بيحب الدفا.	assets/images/catalog/herb-basil.jpg	\N	6.00	\N	Herb	60	t	bright	3	easy	t	2026-11-30 13:29:19.04005+02	{}	ريحان (حبق)	f
seeds-balta	7	Balta red seeds (Syngenta)	Hybrid variety: continuous fruit set, fast colouring, strong field performance.	صنف هجين: عقد مستمر وتلوين سريع وأداء مميز بالحقل.	icon:seed	\N	45.00	\N	Syngenta	40	f	\N	\N	\N	\N	2026-11-30 14:44:51.046385+02	{}	بذور بالتا الأحمر (سينجنتا)	t
seeds-kiroy	7	Kiroy yellow seeds (Syngenta)	Yellow hybrid: continuous fruit set and fast colouring.	صنف هجين أصفر: عقد مستمر وتلوين سريع.	icon:seed	\N	45.00	\N	Syngenta	40	f	\N	\N	\N	\N	2026-11-30 14:44:51.046385+02	{}	بذور كيروي الأصفر (سينجنتا)	t
seeds-melon-power	7	Power melon seeds	Higher yield and a taste you notice.	إنتاج أعلى وجودة بيميزها الطعم.	assets/images/catalog/seeds-melon-power.jpg	\N	40.00	\N	Seeds	40	t	\N	\N	\N	\N	2026-11-30 14:44:51.046385+02	{}	بذور شمام باور	f
felco-7	4	FELCO No. 7 pruning shears	Professional Swiss pruning shears, comfortable and precise.	مقص سويسري احترافي للتقليم بتصميم مريح ودقيق.	icon:tool	\N	260.00	\N	FELCO	15	f	\N	\N	\N	\N	2026-11-30 14:44:51.046385+02	{}	مقص تقليم FELCO رقم 7	t
seeds-kousa-lama	4	Lama F1 zucchini seeds	Hybrid zucchini for open fields and greenhouses.	صنف كوسا هجين للزراعة المكشوفة والبيوت البلاستيكية.	icon:seed	\N	35.00	\N	F1	40	f	\N	\N	\N	\N	2026-11-30 14:44:51.046385+02	{}	بذور كوسا لما Lama F1	t
pandora-sprayer	3	PANDORA agricultural sprayer	A spraying pump for treatments and feeds. New containers just in.	طرمبة رش زراعية للمبيدات والأسمدة. وصلت كونتينرات جديدة.	icon:tool	\N	450.00	\N	New	8	f	\N	\N	\N	\N	2026-11-30 14:44:51.046385+02	{}	ماكينة رش زراعية PANDORA	t
apricot-mestkawi	1	Mestkawi apricot	Fragrant local apricot, ripe in May.	مشمش بلدي عطري، بيطلع بأيار.	assets/images/catalog/apricot-mestkawi.jpg	\N	35.00	\N	Baladi	25	t	bright	7	moderate	t	2026-11-30 13:29:19.04005+02	{}	مشمش مستكاوي	f
date-medjool	1	Medjool date palm (offshoot)	A Medjool offshoot from Jericho; loves heat and sun.	فسيلة مجهول من أريحا، بتحب الحر والشمس.	assets/images/catalog/date-medjool.jpg	\N	150.00	\N	Jericho	11	t	bright	7	moderate	t	2026-11-30 13:29:19.04005+02	{}	نخلة مجهول (فسيلة)	f
succulent	2	Echeveria Succulent	A rosette of soft blue-green leaves in a hand-made pot. Small, neat and safe around pets.	وردة من أوراق خضراء مزرقة بأصيص مصنوع يدوياً. صغيرة ومرتبة وآمنة للحيوانات.	assets/images/store_succulent.jpg	\N	16.00	\N	Compact	20	f	bright	12	easy	t	2026-11-29 10:01:03.0399+02	{}	إشيفيريا (نبتة عصارية)	t
fig-khdari	1	Khdari fig	A sweet green fig, one of our finest. Fruits in summer.	تين أخضر حلو، من أطيب أصناف بلادنا. بيحمل بالصيف.	assets/images/catalog/fig-khdari.jpg	\N	30.00	\N	Baladi	39	t	bright	7	easy	t	2026-11-30 13:29:19.04005+02	{}	تين خضاري	f
bird-of-paradise	5	Bird of Paradise	Tall, paddle-shaped leaves that make a bold statement. Loves sun and a little humidity.	أوراق طويلة على شكل مجداف بتلفت النظر. بتحب الشمس وشوية رطوبة.	assets/images/store_bird_of_paradise.jpg	\N	58.00	\N	Statement	19	f	bright	7	moderate	f	2026-11-29 10:01:03.0399+02	{}	عصفور الجنة (ستريليتزيا)	t
calathea-orbifolia	1	Calathea Orbifolia	Round, silver-striped leaves that fold up at night. Likes humid air and soft, filtered light.	أوراق دائرية بخطوط فضية بتنطوي بالليل. بتحب الهوا الرطب والضوء الناعم.	assets/images/calathea_orbifolia.jpg	\N	32.00	\N	Pet Friendly	20	f	indirect	4	expert	t	2026-11-29 10:01:03.0399+02	{}	كالاثيا أوربيفوليا	t
olive-tree	3	Olive Tree	A young Nabali olive tree, the pride of Palestinian hills. Hardy, drought tolerant and happy in a big pot on a sunny balcony.	شجرة زيتون نبالي صغيرة، فخر جبال فلسطين. قوية وبتتحمل العطش، وبتعيش مبسوطة بأصيص كبير على بلكونة مشمسة.	assets/images/olive_2.jpg	\N	68.00	\N	Patio Ready	2	f	bright	10	easy	t	2026-11-29 10:01:03.0399+02	{}	شجرة زيتون	t
neem-spray	7	Organic Neem Spray	Cold-pressed neem oil spray. Treats leaf spots, mildew and common pests without harsh chemicals.	بخاخ زيت النيم المعصور على البارد. بيعالج بقع الأوراق والبياض والحشرات الشائعة بدون كيماويات قاسية.	icon:spray	\N	14.50	\N	Organic	20	f	\N	\N	\N	\N	2026-11-29 10:01:03.0399+02	{pests,fungus}	بخاخ زيت النيم العضوي	t
nordic-pot	2	Nordic Pot (8")	Hand-thrown ceramic pot with a drainage hole and saucer. Fits plants up to 20 cm wide.	أصيص فخار مصنوع يدوياً مع فتحة تصريف وصحن. بيناسب نباتات لحد 20 سم عرض.	assets/images/store_nordic_pot.jpg	\N	22.00	\N	Artisan	20	f	\N	\N	\N	\N	2026-11-29 10:01:03.0399+02	{}	أصيص نوردك (8 إنش)	t
copper-fungicide	7	Copper Fungicide Spray	Copper spray against fungal and bacterial leaf spots, blight and downy mildew. Spray both sides of the leaves every 7 to 10 days.	بخاخ نحاس ضد بقع الأوراق الفطرية والبكتيرية واللفحة والبياض الزغبي. رش الورقة من الوجهين كل 7 لـ 10 أيام.	icon:spray	\N	18.00	\N	Fungus	25	f	\N	\N	\N	\N	2026-11-29 14:07:34.718212+02	{fungus,bacteria}	بخاخ مبيد فطري نحاسي	t
insecticidal-soap	7	Insecticidal Soap	Potassium soap that kills aphids, whitefly, mealybugs and spider mites on contact. Safe on herbs once rinsed.	صابون بوتاسي بيقتل المن والذبابة البيضا والبق الدقيقي والعنكبوت الأحمر باللمس. آمن على الأعشاب بعد الغسيل.	icon:spray	\N	12.00	\N	Pests	30	f	\N	\N	\N	\N	2026-11-29 14:07:34.718212+02	{pests}	صابون مبيد للحشرات	t
iron-chelate	7	Iron Chelate	Fixes yellow leaves with green veins (iron chlorosis), common in our chalky soil. Water in once a month.	بيعالج اصفرار الأوراق مع بقاء العروق خضرا (نقص الحديد)، منتشر بتربتنا الكلسية. اسقيه مرة بالشهر.	icon:bottle	\N	8.50	\N	Feed	25	f	\N	\N	\N	\N	2026-11-29 14:07:34.718212+02	{nutrients}	حديد مخلبي	t
liquid-fertilizer	7	Balanced Liquid Fertilizer	NPK 7-7-7 with trace elements for pale or yellowing leaves and slow growth. One capful in 1 litre every two weeks.	سماد سائل متوازن 7-7-7 مع عناصر صغرى للأوراق الباهتة أو المصفرّة والنمو البطيء. غطا واحد لكل لتر كل أسبوعين.	icon:bottle	\N	11.00	\N	Feed	35	f	\N	\N	\N	\N	2026-11-29 14:07:34.718212+02	{nutrients}	سماد سائل متوازن	t
root-rescue	7	Root Rot Rescue Kit	Peroxide rinse and fresh airy mix for roots that went soft and brown from too much water. Includes a how-to card.	محلول بيروكسيد وخلطة تربة جديدة متهوية للجذور اللي صارت طرية وبنية من كثرة المي. معه كرت خطوات.	icon:kit	\N	15.00	\N	Root rot	15	f	\N	\N	\N	\N	2026-11-29 14:07:34.718212+02	{rot,fungus}	عبوة علاج تعفن الجذور	t
sticky-traps	7	Yellow Sticky Traps (10)	Catch fungus gnats, whitefly and aphids around indoor plants. Hang one per pot near the soil.	بتصيد ذبابة الفطر والذبابة البيضا والمن حوالين النباتات الداخلية. علّق وحدة لكل أصيص قريب من التربة.	icon:trap	\N	6.00	\N	Pests	40	f	\N	\N	\N	\N	2026-11-29 14:07:34.718212+02	{pests}	مصائد صفراء لاصقة (10)	t
sulfur-powder	7	Garden Sulfur Powder	Fine sulfur for powdery mildew and rust on vegetables, roses and vines. Dust lightly in the cool of the day.	كبريت ناعم للبياض الدقيقي والصدأ على الخضار والورد والعنب. رشّه خفيف وقت البرودة.	icon:powder	\N	9.50	\N	Mildew	30	f	\N	\N	\N	\N	2026-11-29 14:07:34.718212+02	{fungus}	مسحوق كبريت زراعي	t
tool-pruning-shears	2	Pruning shears	Sharp shears for branches up to 2 cm.	مقص حاد للأغصان لحد 2 سم.	assets/images/catalog/tool-pruning-shears.jpg	\N	45.00	60.00	Tools	38	t	\N	\N	\N	\N	2026-11-30 13:29:19.04005+02	{}	مقص تقليم	f
tool-tooriyeh	2	Hoe (tooriyeh)	For weeding and opening soil around trees.	للتعشيب وفتح الأرض حوالين الشجر.	icon:tool	\N	40.00	\N	Tools	30	f	\N	\N	\N	\N	2026-11-30 13:29:19.04005+02	{}	طوريّة	t
topas-100	7	Topas 100 EC (penconazole)	Systemic fungicide for powdery mildew on vines and squash. 100 ml.	مبيد فطري جهازي للبياض الدقيقي على العنب والقرعيات. 100 مل.	icon:spray	\N	55.00	\N	Treatment	30	f	\N	\N	\N	\N	2026-11-30 13:29:19.04005+02	{fungus}	توباز 100 (بنكونازول)	t
score-250	7	Score 250 EC (difenoconazole)	For peacock spot and leaf spots on olives and fruit trees. 100 ml.	لعين الطاووس والتبقعات على الزيتون والأشجار المثمرة. 100 مل.	icon:spray	\N	65.00	\N	Treatment	30	f	\N	\N	\N	\N	2026-11-30 13:29:19.04005+02	{fungus}	سكور 250 (ديفينوكونازول)	t
ridomil-gold	7	Ridomil Gold (metalaxyl-M)	For root and collar rot and downy mildew. 250 ml.	لعفن الجذور وتعفّن الرقبة والبياض الزغبي. 250 مل.	icon:spray	\N	70.00	\N	Treatment	30	f	\N	\N	\N	\N	2026-11-30 13:29:19.04005+02	{rot,fungus}	ريدوميل جولد (ميتالاكسيل-م)	t
tracer-spinosad	7	Tracer (spinosad)	For the olive fruit fly and caterpillars; of natural origin. 50 ml.	لذبابة ثمار الزيتون وديدان الخضار، من أصل طبيعي. 50 مل.	icon:spray	\N	90.00	\N	Treatment	30	f	\N	\N	\N	\N	2026-11-30 13:29:19.04005+02	{pests}	تريسر (سبينوساد)	t
brandt-saf-t-side	7	BRANDT Saf-T-Side (petroleum oil)	Spray oil for scale insects, aphids and spider mites on citrus and olives. 1 L.	زيت رش بترولي للحشرات القشرية والمن والعنكبوت الأحمر على الحمضيات والزيتون. 1 لتر.	icon:spray	\N	55.00	\N	BRANDT	30	f	\N	\N	\N	\N	2026-11-30 14:32:18.290425+02	{pests}	سيف-تي-سايد (زيت بترولي) – BRANDT	t
brandt-sesamin	7	BRANDT Sesamin (sesame oil)	Natural sesame oil for soft-bodied insects and powdery mildew. 1 L.	زيت سمسم طبيعي للحشرات الناعمة والبياض الدقيقي. 1 لتر.	icon:spray	\N	60.00	\N	BRANDT	30	f	\N	\N	\N	\N	2026-11-30 14:32:18.290425+02	{pests,fungus}	سيسامين (زيت السمسم) – BRANDT	t
seeds-spinach-greenshine	4	Green Shine spinach seeds (Tokita)	Spinach from Japan's Tokita, with glossy green leaves.	سبانخ من شركة توكيتا اليابانية، أوراق خضرا لامعة.	icon:seed	\N	30.00	\N	Tokita	40	f	\N	\N	\N	\N	2026-11-30 14:44:51.046385+02	{}	بذور سبانخ جرين شاين (توكيتا)	t
maxi-grow-excel	4	MAXI-GROW EXCEL	A growth booster for crops.	منشّط نمو للمحاصيل.	assets/images/catalog/maxi-grow-excel.jpg	\N	60.00	\N	Growth	30	t	\N	\N	\N	\N	2026-11-30 14:44:51.046385+02	{nutrients}	ماكسي جرو إكسل	f
amco-calcipore	4	AMCO CALCIPORE	A calcium feed for fruit.	سماد كالسيوم للثمار.	assets/images/catalog/amco-calcipore.jpg	\N	55.00	\N	Calcium	30	t	\N	\N	\N	\N	2026-11-30 14:44:51.046385+02	{nutrients}	أمكو كالسيبور	f
humic-up	3	HUMIC UP	Humic fertilizer that improves soil and roots. Just arrived.	سماد هيوميك بيحسّن التربة وبيقوّي الجذور. وصل حديثاً.	icon:bag	\N	45.00	\N	New	40	f	\N	\N	\N	\N	2026-11-30 14:44:51.046385+02	{nutrients}	سماد هيومك أب HUMIC UP	t
humic-plus	3	HUMIC PLUS	A boosted humic fertilizer. Just arrived.	سماد هيوميك مدعّم. وصل حديثاً.	icon:bag	\N	50.00	\N	New	40	f	\N	\N	\N	\N	2026-11-30 14:44:51.046385+02	{nutrients}	سماد هيومك بلص HUMIC PLUS	t
hanging-plant	1	Hanging plant	A trailing plant in a hanging pot, for balconies and entrances.	نبتة متدلية بأصيص معلّق، حلوة للبلكونة والمدخل.	assets/images/catalog/hanging-plant.jpg	\N	45.00	\N	Hanging	20	t	indirect	4	easy	f	2026-11-30 14:44:51.046385+02	{}	نبتة معلّقة	f
cactus-dutch	1	Dutch cactus (mixed colours)	A range of Dutch cacti in several colours.	تشكيلة صبار هولندي بعدة ألوان من زاوية الهولندي.	icon:plant	\N	20.00	\N	Cactus	40	f	bright	21	easy	f	2026-11-30 14:44:51.046385+02	{}	صبار هولندي (ألوان مختلفة)	t
seedling-cabbage	1	Cabbage seedlings (tray of 20)	Winter seedlings ready to plant before the rain.	شتلات شتوية جاهزة للزراعة قبل المنخفض.	icon:plant	\N	15.00	\N	Winter	40	f	bright	3	easy	t	2026-11-30 14:44:51.046385+02	{}	شتلة ملفوف (صينية 20)	t
seedling-cauliflower	1	Cauliflower seedlings (tray of 20)	Winter seedlings ready to plant before the rain.	شتلات شتوية جاهزة للزراعة قبل المنخفض.	icon:plant	\N	15.00	\N	Winter	40	f	bright	3	easy	t	2026-11-30 14:44:51.046385+02	{}	شتلة زهرة/قرنبيط (صينية 20)	t
seedling-lettuce	1	Lettuce seedlings (tray of 20)	Winter seedlings ready to plant before the rain.	شتلات شتوية جاهزة للزراعة قبل المنخفض.	icon:plant	\N	15.00	\N	Winter	40	f	bright	3	easy	t	2026-11-30 14:44:51.046385+02	{}	شتلة خس (صينية 20)	t
actigard	7	Actigard 50WG (Syngenta)	A plant activator that strengthens the plant's own defence against fungal and bacterial disease.	منشّط مناعة النبات، بيقوّي دفاع النبتة ضد الأمراض الفطرية والبكتيرية.	assets/images/catalog/actigard.jpg	\N	95.00	\N	Syngenta	20	t	\N	\N	\N	\N	2026-11-30 15:01:50.883049+02	{fungus,bacteria}	أكتيجارد 50WG (سينجنتا)	f
seeds-black-beauty	7	Black Beauty eggplant seeds	Glossy black eggplant with a generous yield.	باذنجان أسود لامع، إنتاج غزير.	assets/images/catalog/seeds-black-beauty.jpg	\N	35.00	\N	Seeds	40	t	\N	\N	\N	\N	2026-11-30 15:01:50.883049+02	{}	بذور باذنجان بلاك بيوتي	f
alga-600	7	Alga 600 (seaweed extract)	Seaweed extract for yield, quality and stress tolerance.	مستخلص طحالب بحرية للإنتاجية والجودة وتحمّل الإجهاد.	assets/images/catalog/alga-600.jpg	\N	65.00	\N	Seaweed	30	t	\N	\N	\N	\N	2026-11-30 15:01:50.883049+02	{nutrients}	الجا 600 (مستخلص طحالب)	f
agri-fer	4	Agri-Fer 6% (iron chelate)	Iron chelate that fixes iron shortage and yellow leaves.	شيلات الحديد بيعالج نقص الحديد واصفرار الأوراق.	assets/images/catalog/agri-fer.jpg	\N	55.00	\N	Iron	30	t	\N	\N	\N	\N	2026-11-30 15:01:50.883049+02	{nutrients}	أجري فير 6% (حديد مخلبي)	f
felco-611	4	FELCO 611 pruning saw	A Swiss pruning saw for thick branches.	منشار تقليم سويسري للأغصان الغليظة.	assets/images/catalog/felco-611.jpg	\N	150.00	\N	FELCO	15	t	\N	\N	\N	\N	2026-11-30 15:01:50.883049+02	{}	منشار تقليم FELCO 611	f
miticide	4	Miticide (insects and mites)	Controls insects and mites on many crops.	لمكافحة الحشرات والعناكب بمختلف المحاصيل.	assets/images/catalog/miticide.jpg	\N	70.00	\N	Pests	25	t	\N	\N	\N	\N	2026-11-30 15:01:50.883049+02	{pests}	مايتيسايد (مبيد حشرات وعناكب)	f
floramite	4	Floramite 24 SC	A specialist miticide, fast on the moving stages.	مبيد متخصص للعناكب، فعّال وسريع على الأطوار المتحركة.	assets/images/catalog/floramite.jpg	\N	120.00	\N	Mites	20	t	\N	\N	\N	\N	2026-11-30 15:01:50.883049+02	{pests}	فلوراميت 24 SC	f
seeds-pea-kelvedon	4	Kelvedon Wonder pea seeds	Sweet early peas for winter sowing.	بازيلاء بدرية حلوة للزراعة الشتوية.	assets/images/catalog/seeds-pea-kelvedon.jpg	\N	25.00	\N	Seeds	40	t	\N	\N	\N	\N	2026-11-30 15:01:50.883049+02	{}	بذور بازيلاء كيلفادون ويندر	f
peperomia	1	Peperomia	A small easy houseplant with glossy fleshy leaves.	نبتة داخلية صغيرة وسهلة، أوراقها لحمية لامعة.	icon:plant	\N	25.00	\N	Indoor	30	f	indirect	7	easy	t	2026-11-30 14:44:51.046385+02	{}	بيبروميا	t
amcostrin	2	Amcostrin 6% EDDHA (iron)	Highly stable iron chelate for yellow leaves in chalky soil. New stock just in.	حديد مخلبي عالي الثبات لاصفرار الأوراق بالأرض الكلسية. وصلت كمية جديدة.	assets/images/catalog/amcostrin.jpg	\N	600.00	\N	New	10	t	\N	\N	\N	\N	2026-11-30 15:01:50.883049+02	{nutrients}	أمكوسترين 6% EDDHA (حديد)	f
complesal-ascofol	2	Complesal Ascofol (seaweed)	Ascophyllum nodosum seaweed extract, rich in organic matter and micronutrients.	مستخلص طحالب Ascophyllum nodosum، غني بالمادة العضوية والعناصر الصغرى.	assets/images/catalog/complesal-ascofol.jpg	\N	60.00	\N	Seaweed	25	t	\N	\N	\N	\N	2026-11-30 15:01:50.883049+02	{nutrients}	كومبليسال أسكوفول (طحالب بحرية)	f
multi-powder	2	Multi Powder (micronutrients, 1 kg)	Zinc, iron, manganese, boron, copper and molybdenum in one mix.	زنك وحديد ومنغنيز وبورون ونحاس وموليبدينوم بتركيبة وحدة.	assets/images/catalog/multi-powder.jpg	\N	45.00	\N	Micro	30	t	\N	\N	\N	\N	2026-11-30 15:01:50.883049+02	{nutrients}	ملتي بودر (خليط عناصر صغرى، 1 كغم)	f
pastel-13-13-13	2	Bastyl 13-13-13 + TE (10 kg)	A balanced water-soluble feed with trace elements.	سماد متوازن ذوّاب بالمي مع عناصر صغرى.	assets/images/catalog/pastel-13-13-13.jpg	\N	120.00	\N	NPK	20	t	\N	\N	\N	\N	2026-11-30 15:01:50.883049+02	{nutrients}	سماد باستيل 13-13-13 + TE (10 كغم)	f
apple	1	Apple sapling	A fruiting plant from Arafeh Nursery, Nablus.	شتلة مثمرة من مشتل عرفة بنابلس.	icon:tree	\N	35.00	\N	Fruit	20	f	bright	7	easy	t	2026-11-30 15:01:50.883049+02	{}	شتلة تفاح	t
guava	1	Guava sapling	A fruiting plant from Arafeh Nursery, Nablus.	شتلة مثمرة من مشتل عرفة بنابلس.	icon:tree	\N	35.00	\N	Fruit	20	f	bright	7	easy	t	2026-11-30 15:01:50.883049+02	{}	شتلة جوافة	t
raspberry	1	Raspberry plant	A fruiting plant from Arafeh Nursery, Nablus.	شتلة مثمرة من مشتل عرفة بنابلس.	icon:tree	\N	35.00	\N	Fruit	20	f	bright	7	easy	t	2026-11-30 15:01:50.883049+02	{}	شتلة توت عليق	t
leili-2000	7	LEILI 2000 (seaweed extract)	Top protection for plants in high heat.	أعلى حماية للنبات مع درجات الحرارة العالية.	assets/images/catalog/leili-2000.jpg	\N	70.00	\N	Heat	30	t	\N	\N	\N	\N	2026-11-30 15:21:39.364373+02	{nutrients,sun}	ليلي 2000 (مستخلص طحالب)	f
proplant	7	Proplant (UPL)	A systemic fungicide for a healthy start and a strong crop.	مبيد فطري جهازي، بداية صحية لمحصول قوي وآمن.	assets/images/catalog/proplant.jpg	\N	80.00	\N	UPL	25	t	\N	\N	\N	\N	2026-11-30 15:21:39.364373+02	{fungus,rot}	دوتان بروبلانت (UPL)	f
fortik-40	7	FORTIK-40	For bigger, better vegetables and fruit.	لزيادة حجم وجودة ثمار الخضراوات والفواكه.	assets/images/catalog/fortik-40.jpg	\N	65.00	\N	Quality	30	t	\N	\N	\N	\N	2026-11-30 15:21:39.364373+02	{nutrients}	فورتيك-40	f
biofish-412	7	BioFish 4-1-2 (fish and seaweed)	Fish and seaweed extract, from the oceans to your farm.	مستخلص الأسماك والطحالب البحرية من محيطات العالم إلى مزرعتك.	assets/images/catalog/biofish-412.jpg	\N	75.00	\N	Organic	30	t	\N	\N	\N	\N	2026-11-30 15:21:39.364373+02	{nutrients}	بايوفيش 4-1-2 (أسماك وطحالب)	f
switch-softguard	7	Switch (Syngenta) + SoftGuard	Long-lasting protection against rot.	حماية طويلة الأمد ضد الأعفان.	assets/images/catalog/switch-softguard.jpg	\N	140.00	\N	Syngenta	15	t	\N	\N	\N	\N	2026-11-30 15:21:39.364373+02	{fungus,rot}	سويتش (سينجنتا) + سوفت جارد	f
glyphosate-360	2	Glyphosate 360 herbicide (20 L)	Herbicide, 360 g/L, 20-litre can.	مبيد أعشاب، تركيز 360 غم/لتر، عبوة 20 لتر.	assets/images/catalog/glyphosate-360.jpg	\N	240.00	\N	Herbicide	15	t	\N	\N	\N	\N	2026-11-30 15:21:39.364373+02	{}	مبيد أعشاب جلايفوسات 360 (20 لتر)	f
confidor-350	2	Confidor 350 (Bayer)	Imidacloprid 350 g/L, 500 ml.	المادة الفعالة إيميداكلوبرايد 350 غم/لتر، عبوة 500 مل.	assets/images/catalog/confidor-350.jpg	\N	90.00	\N	Bayer	20	t	\N	\N	\N	\N	2026-11-30 15:21:39.364373+02	{pests}	كونفيدور 350 (باير)	f
phosphoric-acid	2	Phosphoric acid 85% (10 L) – Max Growth	Grade 0-61-0, a phosphorus source for plants.	تركيبة 0-61-0، مصدر للفوسفور للنبات.	assets/images/catalog/phosphoric-acid.jpg	\N	180.00	\N	Phosphorus	15	t	\N	\N	\N	\N	2026-11-30 15:21:39.364373+02	{nutrients}	حامض الفوسفوريك 85% (10 لتر) – Max Growth	f
urea-46	3	Urea 46% (25 kg)	Nitrogen for olives and trees in winter.	سماد نيتروجين للزيتون والشجر بالشتا.	icon:bag	\N	120.00	\N	Fertilizer	40	f	\N	\N	\N	\N	2026-11-30 13:29:19.04005+02	{nutrients}	يوريا 46% (25 كغم)	t
seeds-italian-veg	2	Italian vegetable seeds (spinach, radish, rocket)	Premium Italian vegetable seeds, limited offer.	بذور خضار مميزة صناعة إيطالية، عرض لفترة محدودة.	assets/images/catalog/seeds-italian-veg.jpg	\N	65.00	\N	Italy	40	t	\N	\N	\N	\N	2026-11-30 15:21:39.364373+02	{}	بذور خضار إيطالية (سبانخ، فجل، جرجير)	f
compost-organic	3	Organic compost (25 L)	Improves and feeds the soil gently, for all plants.	بيحسّن التربة ويغذّيها بلطف، لكل النباتات.	icon:bag	\N	35.00	\N	Fertilizer	40	f	\N	\N	\N	\N	2026-11-30 13:29:19.04005+02	{nutrients}	كمبوست عضوي (25 لتر)	t
manure-baladi	3	Aged farm manure (25 kg)	Well-rotted farm manure, odourless, for trees and vegetables.	سماد بلدي متخمّر بدون روايح، للشجر والخضار.	icon:bag	\N	30.00	\N	Fertilizer	40	f	\N	\N	\N	\N	2026-11-30 13:29:19.04005+02	{nutrients}	زبل بلدي مخمّر (25 كغم)	t
npk-20-20-20	3	Balanced NPK 20-20-20 (1 kg)	Water-soluble feed for leafy growth, with trace elements.	سماد ذوّاب بالمي للنمو الخضري، مع عناصر صغرى.	icon:bag	\N	45.00	55.00	Fertilizer	40	f	\N	\N	\N	\N	2026-11-30 13:29:19.04005+02	{nutrients}	سماد متوازن 20-20-20 ذوّاب (1 كغم)	t
sequestrene-138	3	Sequestrene 138 Fe (iron chelate)	Fixes yellow leaves from iron shortage in our chalky soil. 250 g.	بيعالج اصفرار الأوراق من نقص الحديد بأرضنا الكلسية. 250 غم.	icon:bag	\N	40.00	\N	Fertilizer	40	f	\N	\N	\N	\N	2026-11-30 13:29:19.04005+02	{nutrients}	سيكويسترين 138 (حديد مخلبي)	t
bortrac-boron	3	Bortrac (boron for olives)	Liquid boron that improves olive fruit set. 1 L.	بورون سائل بيحسّن عقد الزهر بالزيتون. 1 لتر.	icon:bag	\N	45.00	\N	Fertilizer	40	f	\N	\N	\N	\N	2026-11-30 13:29:19.04005+02	{nutrients}	بورتراك (بورون للزيتون)	t
humic-acid	3	Humic acid	Strengthens roots and fertilizer uptake. 1 L.	بيقوّي الجذور وبيحسّن امتصاص السماد. 1 لتر.	icon:bag	\N	40.00	\N	Fertilizer	40	f	\N	\N	\N	\N	2026-11-30 13:29:19.04005+02	{nutrients}	أحماض هيومك	t
osmocote	3	Osmocote (6-month slow release)	Granules that feed potted plants for six months. 750 g.	حبيبات بتغذّي نباتات القواوير لست شهور. 750 غم.	icon:bag	\N	50.00	\N	Fertilizer	40	f	\N	\N	\N	\N	2026-11-30 13:29:19.04005+02	{nutrients}	أوزموكوت (سماد بطيء 6 شهور)	t
product-d59e	2	نبات		زينه	/uploads/1795952917760-430e3eaa9ef8.png	\N	15.00	\N	New	9	f	\N	\N	\N	\N	2026-11-29 13:48:37.830381+02	{}	\N	t
\.


--
-- Data for Name: users; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.users (id, role, full_name, full_name_ar, email, password_hash, phone, created_at, city, settings, read_notifications, blocked) FROM stdin;
1	admin	Ahmad Al-Jabi	أحمد الجابي	ahmad@smartplant.com	$2a$10$/JaFWr7uuAYQOc.3lSigcOklj4GohRaN94SKchT7GR6Vbd.KAAvMC	\N	2026-11-29 10:01:03.0399+02	\N	{}	{}	f
2	admin	Yazan Fallah	يزن فلاح	yazan@smartplant.com	$2a$10$/JaFWr7uuAYQOc.3lSigcOklj4GohRaN94SKchT7GR6Vbd.KAAvMC	\N	2026-11-29 10:01:03.0399+02	\N	{}	{}	f
4	courier	Baraa Abu Halimeh	براء أبو حليمة	baraa@smartplant.com	$2a$10$xLsKbqraZVTj.e9sb33Q6ODkLTz5NSX1EjMGt/hBWyCkcOmevwiPC	+970 59 555 1010	2026-11-29 10:01:03.0399+02	\N	{}	{}	f
5	courier	Mohammad Dawabsheh	محمد دوابشة	mohammad@smartplant.com	$2a$10$xLsKbqraZVTj.e9sb33Q6ODkLTz5NSX1EjMGt/hBWyCkcOmevwiPC	+970 59 555 2020	2026-11-29 10:01:03.0399+02	\N	{}	{}	f
6	vendor	Samer Odeh	\N	greenroots@smartplant.com	$2a$10$ipLSaejHjuuT.iT5biVRlOlMsFbie4ABR6ySarqJ01V8rkLn5N2M2	+970 9 238 4411	2026-11-29 10:01:03.0399+02	\N	{}	{}	f
7	vendor	Rania Tamimi	\N	ceramics@smartplant.com	$2a$10$ipLSaejHjuuT.iT5biVRlOlMsFbie4ABR6ySarqJ01V8rkLn5N2M2	+970 2 222 7788	2026-11-29 10:01:03.0399+02	\N	{}	{}	f
8	vendor	Khaled Jarrar	\N	olive@smartplant.com	$2a$10$ipLSaejHjuuT.iT5biVRlOlMsFbie4ABR6ySarqJ01V8rkLn5N2M2	+970 4 250 3399	2026-11-29 10:01:03.0399+02	\N	{}	{}	f
26	vendor	Agricare	\N	sabi@smartplant.com	$2a$10$vlLx9KJVewXxuDoIPI5MD.r/BVUeh0gnrw6m7.4TXJ/KJckbAa7vy	\N	2026-11-30 16:26:56.584584+02	\N	{}	{}	f
27	vendor	Agrimatco Palestine	\N	miqdadi@smartplant.com	$2a$10$vlLx9KJVewXxuDoIPI5MD.r/BVUeh0gnrw6m7.4TXJ/KJckbAa7vy	\N	2026-11-30 16:26:56.587062+02	\N	{}	{}	f
28	vendor	احمد الجابي	\N	jabiahmad@smartplant.com	$2a$10$EbNEUKSqh6nrt0DylW7/1OoCCRqlYOxuPuIsQWjw9ZGlNUxptEZqO	0594556827	2026-12-02 15:57:32.361353+02	\N	{}	{}	f
3	expert	م. محمود ياسين	م. محمود ياسين	engineer@smartplant.com	$2a$10$4sKTUewtCkAVLu00aDgOleUnH5rMEDr6f/3igeUSZOWYxYuzGzpiu	\N	2026-11-29 10:01:03.0399+02	\N	{}	{}	f
30	customer	Hazem Jabi	\N	hazemjabi2@gmail.com	\N	\N	2026-12-03 16:42:13.873583+02	\N	{}	{}	f
9	customer	Elena Haddad	\N	elena.rossi@botanica.io	$2a$10$n.0GBcbvf2hztcZOuuxBi.iMMgSihT2Z4wyQqdMbkAy6PCv2buvFm	+970 59 123 4567	2026-11-29 10:01:03.0399+02	غزة	{"offers": false, "celsius": true, "orderUpdates": true, "wateringReminders": true}	{tip-2026-11,weather-rain-2026-11-30,water-1-1795384800000,order-SP-1050-processing,order-SP-1042-delivered,order-SP-1041-delivered,order-SP-1059-delivered,weather-rain-2026-12-02,order-SP-1060-processing,tip-2026-12,order-SP-1061-processing,order-SP-1060-cancelled,weather-rain-2026-12-03,weather-rain-2026-12-04,order-SP-1062-delivered,order-SP-1065-processing,order-SP-1064-cancelled}	f
21	customer	yahya aghbar	\N	yahaya@botanica.io	$2a$10$YP3J.eaMf2v5aWK7bq.J5uCWNbfmHUrVk90LuwfwEeQcrs8ag8sOC	\N	2026-11-29 11:22:44.766804+02	\N	{}	{order-SP-1053-cancelled,order-SP-1052-cancelled,order-SP-1051-shipped,tip-2026-11,order-SP-1051-delivered}	f
25	customer	Ayham baarah	\N	ayhambaarah@botanica.io	$2a$10$MuJUT0uV5nPIW2YHncgIo.bEneDVa4Jfc/1upG2QjEm.NshFvjDHq	\N	2026-11-30 11:33:06.234191+02	\N	{}	{}	f
39	customer	ahmad JABI	\N	jabiahmad11@gmail.com	$2a$10$aHFKbnLWODHYfzeBRh./EOyX6jmxtUNP.x5wXf/w.HFZH4k4xERaO	\N	2026-12-05 10:18:26.465763+02	\N	{}	{tip-2026-12,order-SP-1070-processing,order-SP-1069-delivered}	f
31	customer	احمد هارون طاهر جابي	\N	s12217006@stu.najah.edu	$2a$10$PchaqUglL4P1L9aw3e3UlOO3lme.2ptbxp8lXtpvYLf.VntAjV55G	\N	2026-12-04 10:28:15.205524+02	\N	{}	{tip-2026-12}	f
42	customer	يزن	\N	yazanloay0@gmail.com	$2a$10$quQWu15VmIJ5LNe1VYE07u3EcdTGR94RmsxIzNYPzyRn8J6VCWMHK	\N	2026-12-06 15:26:50.206252+02	\N	{}	{tip-2026-12,weather-rain-2026-12-06,weather-rain-2026-12-07,order-SP-1071-processing,order-SP-1071-delivered}	f
\.


--
-- Data for Name: visits; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.visits (id, expert_id, customer_id, day, slot, city, street, phone, note, status, created_at, label, lat, lng, report_diagnosis, report_steps, report_products, follow_up, reported_at) FROM stdin;
2	3	9	2026-12-03	13:00 – 15:00	Nablus	Rafidia St. 14	+970 59 123 4567	بدي أعرف شو أزرع بالبلكونة.	accepted	2026-11-29 12:28:49.496957+02	Home	32.2262	35.2381	\N	\N	{}	\N	\N
7	3	31	2026-12-06	09:00 – 11:00	Nablus	نابلس	+972594556827	اوراق الليمون	accepted	2026-12-05 11:32:05.806048+02	البيت	32.22724626640304	35.29981136848272	\N	\N	{}	\N	\N
8	3	39	2026-12-08	09:00 – 11:00	Nablus	شارع المياه	970594556827	تشوف الحديقه	pending	2026-12-05 12:22:26.94047+02	البيت	32.227181523705994	35.29989379262145	\N	\N	{}	\N	\N
9	3	42	2026-12-08	11:00 – 13:00	Nablus	فلاح	056666666	يشوف الزيتون	pending	2026-12-06 15:36:15.141381+02	المنزل	32.22757318421873	35.29942076681993	\N	\N	{}	\N	\N
\.


--
-- Name: addresses_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.addresses_id_seq', 11, true);


--
-- Name: chat_messages_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.chat_messages_id_seq', 18, true);


--
-- Name: chat_threads_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.chat_threads_id_seq', 19, true);


--
-- Name: companies_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.companies_id_seq', 10, true);


--
-- Name: expert_reviews_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.expert_reviews_id_seq', 3, true);


--
-- Name: expert_services_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.expert_services_id_seq', 15, true);


--
-- Name: feedback_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.feedback_id_seq', 6, true);


--
-- Name: garden_events_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.garden_events_id_seq', 25, true);


--
-- Name: garden_plants_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.garden_plants_id_seq', 11, true);


--
-- Name: notifications_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.notifications_id_seq', 65, true);


--
-- Name: order_code_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.order_code_seq', 1071, true);


--
-- Name: order_items_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.order_items_id_seq', 39, true);


--
-- Name: orders_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.orders_id_seq', 30, true);


--
-- Name: password_resets_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.password_resets_id_seq', 15, true);


--
-- Name: plant_checkups_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.plant_checkups_id_seq', 1, true);


--
-- Name: post_comments_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.post_comments_id_seq', 3, true);


--
-- Name: posts_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.posts_id_seq', 9, true);


--
-- Name: product_offers_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.product_offers_id_seq', 5, true);


--
-- Name: product_questions_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.product_questions_id_seq', 3, true);


--
-- Name: product_reviews_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.product_reviews_id_seq', 15, true);


--
-- Name: product_variants_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.product_variants_id_seq', 2, true);


--
-- Name: users_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.users_id_seq', 42, true);


--
-- Name: visits_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.visits_id_seq', 9, true);


--
-- Name: addresses addresses_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.addresses
    ADD CONSTRAINT addresses_pkey PRIMARY KEY (id);


--
-- Name: chat_messages chat_messages_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.chat_messages
    ADD CONSTRAINT chat_messages_pkey PRIMARY KEY (id);


--
-- Name: chat_threads chat_threads_expert_id_other_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.chat_threads
    ADD CONSTRAINT chat_threads_expert_id_other_id_key UNIQUE (expert_id, other_id);


--
-- Name: chat_threads chat_threads_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.chat_threads
    ADD CONSTRAINT chat_threads_pkey PRIMARY KEY (id);


--
-- Name: companies companies_name_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.companies
    ADD CONSTRAINT companies_name_key UNIQUE (name);


--
-- Name: companies companies_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.companies
    ADD CONSTRAINT companies_pkey PRIMARY KEY (id);


--
-- Name: companies companies_user_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.companies
    ADD CONSTRAINT companies_user_id_key UNIQUE (user_id);


--
-- Name: coupons coupons_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coupons
    ADD CONSTRAINT coupons_pkey PRIMARY KEY (code);


--
-- Name: courier_cities courier_cities_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.courier_cities
    ADD CONSTRAINT courier_cities_pkey PRIMARY KEY (courier_id, city);


--
-- Name: couriers couriers_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.couriers
    ADD CONSTRAINT couriers_pkey PRIMARY KEY (user_id);


--
-- Name: expert_blocked_slots expert_blocked_slots_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.expert_blocked_slots
    ADD CONSTRAINT expert_blocked_slots_pkey PRIMARY KEY (expert_id, day, slot);


--
-- Name: expert_reviews expert_reviews_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.expert_reviews
    ADD CONSTRAINT expert_reviews_pkey PRIMARY KEY (id);


--
-- Name: expert_services expert_services_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.expert_services
    ADD CONSTRAINT expert_services_pkey PRIMARY KEY (id);


--
-- Name: experts experts_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.experts
    ADD CONSTRAINT experts_pkey PRIMARY KEY (user_id);


--
-- Name: favorites favorites_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.favorites
    ADD CONSTRAINT favorites_pkey PRIMARY KEY (user_id, product_id);


--
-- Name: feedback feedback_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.feedback
    ADD CONSTRAINT feedback_pkey PRIMARY KEY (id);


--
-- Name: garden_events garden_events_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.garden_events
    ADD CONSTRAINT garden_events_pkey PRIMARY KEY (id);


--
-- Name: garden_plants garden_plants_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.garden_plants
    ADD CONSTRAINT garden_plants_pkey PRIMARY KEY (id);


--
-- Name: notifications notifications_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.notifications
    ADD CONSTRAINT notifications_pkey PRIMARY KEY (id);


--
-- Name: order_company_ready order_company_ready_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.order_company_ready
    ADD CONSTRAINT order_company_ready_pkey PRIMARY KEY (order_id, company_id);


--
-- Name: order_items order_items_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.order_items
    ADD CONSTRAINT order_items_pkey PRIMARY KEY (id);


--
-- Name: orders orders_code_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_code_key UNIQUE (code);


--
-- Name: orders orders_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_pkey PRIMARY KEY (id);


--
-- Name: password_resets password_resets_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.password_resets
    ADD CONSTRAINT password_resets_pkey PRIMARY KEY (id);


--
-- Name: plant_checkups plant_checkups_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plant_checkups
    ADD CONSTRAINT plant_checkups_pkey PRIMARY KEY (id);


--
-- Name: post_comments post_comments_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.post_comments
    ADD CONSTRAINT post_comments_pkey PRIMARY KEY (id);


--
-- Name: post_likes post_likes_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.post_likes
    ADD CONSTRAINT post_likes_pkey PRIMARY KEY (post_id, user_id);


--
-- Name: posts posts_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.posts
    ADD CONSTRAINT posts_pkey PRIMARY KEY (id);


--
-- Name: product_categories product_categories_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_categories
    ADD CONSTRAINT product_categories_pkey PRIMARY KEY (product_id, category);


--
-- Name: product_offers product_offers_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_offers
    ADD CONSTRAINT product_offers_pkey PRIMARY KEY (id);


--
-- Name: product_questions product_questions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_questions
    ADD CONSTRAINT product_questions_pkey PRIMARY KEY (id);


--
-- Name: product_reviews product_reviews_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_reviews
    ADD CONSTRAINT product_reviews_pkey PRIMARY KEY (id);


--
-- Name: product_reviews product_reviews_product_id_user_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_reviews
    ADD CONSTRAINT product_reviews_product_id_user_id_key UNIQUE (product_id, user_id);


--
-- Name: product_variants product_variants_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_variants
    ADD CONSTRAINT product_variants_pkey PRIMARY KEY (id);


--
-- Name: products products_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_pkey PRIMARY KEY (id);


--
-- Name: users users_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_pkey PRIMARY KEY (id);


--
-- Name: visits visits_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.visits
    ADD CONSTRAINT visits_pkey PRIMARY KEY (id);


--
-- Name: addresses_one_default; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX addresses_one_default ON public.addresses USING btree (user_id) WHERE is_default;


--
-- Name: cart_items_line; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX cart_items_line ON public.cart_items USING btree (user_id, product_id, COALESCE(variant_id, (0)::bigint));


--
-- Name: chat_messages_thread_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX chat_messages_thread_idx ON public.chat_messages USING btree (thread_id, sent_at);


--
-- Name: chat_threads_company_other; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX chat_threads_company_other ON public.chat_threads USING btree (company_id, other_id) WHERE (company_id IS NOT NULL);


--
-- Name: feedback_user_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX feedback_user_idx ON public.feedback USING btree (user_id, created_at DESC);


--
-- Name: notifications_user; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX notifications_user ON public.notifications USING btree (user_id, created_at DESC);


--
-- Name: order_items_line; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX order_items_line ON public.order_items USING btree (order_id, product_id, COALESCE(variant_id, (0)::bigint));


--
-- Name: orders_courier_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX orders_courier_idx ON public.orders USING btree (courier_id);


--
-- Name: orders_customer_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX orders_customer_idx ON public.orders USING btree (customer_id);


--
-- Name: plant_checkups_plant_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX plant_checkups_plant_idx ON public.plant_checkups USING btree (plant_id, created_at);


--
-- Name: post_comments_post_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX post_comments_post_idx ON public.post_comments USING btree (post_id, created_at);


--
-- Name: posts_company_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX posts_company_idx ON public.posts USING btree (company_id, created_at DESC);


--
-- Name: posts_created_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX posts_created_idx ON public.posts USING btree (created_at DESC);


--
-- Name: product_offers_product_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX product_offers_product_idx ON public.product_offers USING btree (product_id, status);


--
-- Name: product_questions_product_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX product_questions_product_idx ON public.product_questions USING btree (product_id, created_at DESC);


--
-- Name: product_variants_product; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX product_variants_product ON public.product_variants USING btree (product_id);


--
-- Name: users_email_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX users_email_key ON public.users USING btree (lower(email));


--
-- Name: visits_slot_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX visits_slot_key ON public.visits USING btree (expert_id, day, slot) WHERE (status = ANY (ARRAY['pending'::public.visit_status, 'accepted'::public.visit_status]));


--
-- Name: addresses addresses_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.addresses
    ADD CONSTRAINT addresses_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: cart_items cart_items_product_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cart_items
    ADD CONSTRAINT cart_items_product_id_fkey FOREIGN KEY (product_id) REFERENCES public.products(id) ON DELETE CASCADE;


--
-- Name: cart_items cart_items_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cart_items
    ADD CONSTRAINT cart_items_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: cart_items cart_items_variant_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cart_items
    ADD CONSTRAINT cart_items_variant_id_fkey FOREIGN KEY (variant_id) REFERENCES public.product_variants(id) ON DELETE CASCADE;


--
-- Name: chat_messages chat_messages_sender_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.chat_messages
    ADD CONSTRAINT chat_messages_sender_id_fkey FOREIGN KEY (sender_id) REFERENCES public.users(id);


--
-- Name: chat_messages chat_messages_thread_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.chat_messages
    ADD CONSTRAINT chat_messages_thread_id_fkey FOREIGN KEY (thread_id) REFERENCES public.chat_threads(id) ON DELETE CASCADE;


--
-- Name: chat_threads chat_threads_company_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.chat_threads
    ADD CONSTRAINT chat_threads_company_id_fkey FOREIGN KEY (company_id) REFERENCES public.companies(id) ON DELETE CASCADE;


--
-- Name: chat_threads chat_threads_expert_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.chat_threads
    ADD CONSTRAINT chat_threads_expert_id_fkey FOREIGN KEY (expert_id) REFERENCES public.experts(user_id) ON DELETE CASCADE;


--
-- Name: chat_threads chat_threads_other_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.chat_threads
    ADD CONSTRAINT chat_threads_other_id_fkey FOREIGN KEY (other_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: companies companies_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.companies
    ADD CONSTRAINT companies_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: courier_cities courier_cities_courier_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.courier_cities
    ADD CONSTRAINT courier_cities_courier_id_fkey FOREIGN KEY (courier_id) REFERENCES public.couriers(user_id) ON DELETE CASCADE;


--
-- Name: couriers couriers_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.couriers
    ADD CONSTRAINT couriers_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: expert_blocked_slots expert_blocked_slots_expert_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.expert_blocked_slots
    ADD CONSTRAINT expert_blocked_slots_expert_id_fkey FOREIGN KEY (expert_id) REFERENCES public.experts(user_id) ON DELETE CASCADE;


--
-- Name: expert_reviews expert_reviews_expert_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.expert_reviews
    ADD CONSTRAINT expert_reviews_expert_id_fkey FOREIGN KEY (expert_id) REFERENCES public.experts(user_id) ON DELETE CASCADE;


--
-- Name: expert_reviews expert_reviews_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.expert_reviews
    ADD CONSTRAINT expert_reviews_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: expert_services expert_services_expert_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.expert_services
    ADD CONSTRAINT expert_services_expert_id_fkey FOREIGN KEY (expert_id) REFERENCES public.experts(user_id) ON DELETE CASCADE;


--
-- Name: experts experts_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.experts
    ADD CONSTRAINT experts_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: favorites favorites_product_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.favorites
    ADD CONSTRAINT favorites_product_id_fkey FOREIGN KEY (product_id) REFERENCES public.products(id) ON DELETE CASCADE;


--
-- Name: favorites favorites_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.favorites
    ADD CONSTRAINT favorites_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: feedback feedback_replied_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.feedback
    ADD CONSTRAINT feedback_replied_by_fkey FOREIGN KEY (replied_by) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: feedback feedback_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.feedback
    ADD CONSTRAINT feedback_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: garden_events garden_events_plant_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.garden_events
    ADD CONSTRAINT garden_events_plant_id_fkey FOREIGN KEY (plant_id) REFERENCES public.garden_plants(id) ON DELETE CASCADE;


--
-- Name: garden_plants garden_plants_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.garden_plants
    ADD CONSTRAINT garden_plants_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: notifications notifications_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.notifications
    ADD CONSTRAINT notifications_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: order_company_ready order_company_ready_company_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.order_company_ready
    ADD CONSTRAINT order_company_ready_company_id_fkey FOREIGN KEY (company_id) REFERENCES public.companies(id) ON DELETE CASCADE;


--
-- Name: order_company_ready order_company_ready_order_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.order_company_ready
    ADD CONSTRAINT order_company_ready_order_id_fkey FOREIGN KEY (order_id) REFERENCES public.orders(id) ON DELETE CASCADE;


--
-- Name: order_items order_items_order_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.order_items
    ADD CONSTRAINT order_items_order_id_fkey FOREIGN KEY (order_id) REFERENCES public.orders(id) ON DELETE CASCADE;


--
-- Name: order_items order_items_product_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.order_items
    ADD CONSTRAINT order_items_product_id_fkey FOREIGN KEY (product_id) REFERENCES public.products(id);


--
-- Name: order_items order_items_variant_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.order_items
    ADD CONSTRAINT order_items_variant_id_fkey FOREIGN KEY (variant_id) REFERENCES public.product_variants(id);


--
-- Name: orders orders_coupon_code_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_coupon_code_fkey FOREIGN KEY (coupon_code) REFERENCES public.coupons(code);


--
-- Name: orders orders_courier_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_courier_id_fkey FOREIGN KEY (courier_id) REFERENCES public.couriers(user_id);


--
-- Name: orders orders_customer_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_customer_id_fkey FOREIGN KEY (customer_id) REFERENCES public.users(id);


--
-- Name: password_resets password_resets_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.password_resets
    ADD CONSTRAINT password_resets_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: plant_checkups plant_checkups_plant_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plant_checkups
    ADD CONSTRAINT plant_checkups_plant_id_fkey FOREIGN KEY (plant_id) REFERENCES public.garden_plants(id) ON DELETE CASCADE;


--
-- Name: plant_checkups plant_checkups_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plant_checkups
    ADD CONSTRAINT plant_checkups_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: post_comments post_comments_post_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.post_comments
    ADD CONSTRAINT post_comments_post_id_fkey FOREIGN KEY (post_id) REFERENCES public.posts(id) ON DELETE CASCADE;


--
-- Name: post_comments post_comments_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.post_comments
    ADD CONSTRAINT post_comments_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: post_likes post_likes_post_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.post_likes
    ADD CONSTRAINT post_likes_post_id_fkey FOREIGN KEY (post_id) REFERENCES public.posts(id) ON DELETE CASCADE;


--
-- Name: post_likes post_likes_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.post_likes
    ADD CONSTRAINT post_likes_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: posts posts_company_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.posts
    ADD CONSTRAINT posts_company_id_fkey FOREIGN KEY (company_id) REFERENCES public.companies(id) ON DELETE CASCADE;


--
-- Name: posts posts_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.posts
    ADD CONSTRAINT posts_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: product_categories product_categories_product_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_categories
    ADD CONSTRAINT product_categories_product_id_fkey FOREIGN KEY (product_id) REFERENCES public.products(id) ON DELETE CASCADE;


--
-- Name: product_offers product_offers_company_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_offers
    ADD CONSTRAINT product_offers_company_id_fkey FOREIGN KEY (company_id) REFERENCES public.companies(id) ON DELETE CASCADE;


--
-- Name: product_offers product_offers_product_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_offers
    ADD CONSTRAINT product_offers_product_id_fkey FOREIGN KEY (product_id) REFERENCES public.products(id) ON DELETE CASCADE;


--
-- Name: product_questions product_questions_answered_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_questions
    ADD CONSTRAINT product_questions_answered_by_fkey FOREIGN KEY (answered_by) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: product_questions product_questions_product_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_questions
    ADD CONSTRAINT product_questions_product_id_fkey FOREIGN KEY (product_id) REFERENCES public.products(id) ON DELETE CASCADE;


--
-- Name: product_questions product_questions_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_questions
    ADD CONSTRAINT product_questions_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: product_reviews product_reviews_product_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_reviews
    ADD CONSTRAINT product_reviews_product_id_fkey FOREIGN KEY (product_id) REFERENCES public.products(id) ON DELETE CASCADE;


--
-- Name: product_reviews product_reviews_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_reviews
    ADD CONSTRAINT product_reviews_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: product_variants product_variants_product_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_variants
    ADD CONSTRAINT product_variants_product_id_fkey FOREIGN KEY (product_id) REFERENCES public.products(id) ON DELETE CASCADE;


--
-- Name: products products_company_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_company_id_fkey FOREIGN KEY (company_id) REFERENCES public.companies(id);


--
-- Name: visits visits_customer_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.visits
    ADD CONSTRAINT visits_customer_id_fkey FOREIGN KEY (customer_id) REFERENCES public.users(id);


--
-- Name: visits visits_expert_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.visits
    ADD CONSTRAINT visits_expert_id_fkey FOREIGN KEY (expert_id) REFERENCES public.experts(user_id);


--
-- Name: SCHEMA public; Type: ACL; Schema: -; Owner: -
--

REVOKE USAGE ON SCHEMA public FROM PUBLIC;


--
-- PostgreSQL database dump complete
--

\unrestrict 8m6JhvxyJOAGRYIN3NlYN6dMGYnEiOhRKjEfMBdxQY6RiCtcGXmP1U28lwfMlMn

