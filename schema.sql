-- ============================================================
-- RASANSYS — Database Setup
-- PostgreSQL / Supabase compatible schema
-- Model: promoters are ROAMING — not assigned to a fixed market.
-- They pick a market at check-in time for each visit.
-- ============================================================

-- Required for gen_random_uuid()
create extension if not exists pgcrypto;

-- ============================================================
-- Table: users
-- Stores both admin and promoter accounts.
-- ============================================================
create table users (
    id              uuid primary key default gen_random_uuid(),
    name            text not null,
    username        text not null unique,
    password        text not null, -- store as a hashed value, never plain text
    role            text not null check (role in ('admin', 'promoter')),
    active_status   boolean not null default true,
    created_at      timestamptz not null default now()
);

-- ============================================================
-- Table: markets
-- Catalog of markets a promoter can choose to visit. Not tied to
-- any single promoter — any promoter can check in to any market.
-- ============================================================
create table markets (
    id              uuid primary key default gen_random_uuid(),
    name            text not null,
    address         text,
    active_status   boolean not null default true,
    created_at      timestamptz not null default now()
);

-- ============================================================
-- Table: items
-- Products that can be sold/tasted during a visit.
-- ============================================================
create table items (
    id              uuid primary key default gen_random_uuid(),
    item_name       text not null,
    active_status   boolean not null default true,
    created_at      timestamptz not null default now()
);

-- ============================================================
-- Table: visits
-- A single roaming check-in: promoter chooses the market at the
-- moment of the visit, so the market link is captured per-visit
-- rather than via a fixed promoter-market assignment.
-- promoter_id -> users.id: deleting a user removes their visit history (cascade).
-- market_id   -> markets.id: deleting a market removes visits tied to it (cascade).
-- checkin_lat/checkin_lng: GPS captured automatically at check-in time.
-- live_photo_url: photo captured live via rear camera at check-in (proof of presence).
-- ============================================================
create table visits (
    id                  uuid primary key default gen_random_uuid(),
    promoter_id         uuid not null references users(id) on delete cascade,
    market_id           uuid not null references markets(id) on delete cascade,
    visit_date_time     timestamptz not null default now(),
    checkin_lat         numeric(9, 6) not null,
    checkin_lng         numeric(9, 6) not null,
    live_photo_url      text not null,
    tasting_count       integer not null default 0 check (tasting_count >= 0),
    created_at          timestamptz not null default now()
);

-- ============================================================
-- Table: sales_details
-- Line items recorded for a visit (items sold during that visit).
-- visit_id -> visits.id: deleting a visit removes its sales details (cascade).
-- item_id  -> items.id: restrict deletion of an item if it's referenced in
--             historical sales, preserving sales history integrity.
-- ============================================================
create table sales_details (
    id              uuid primary key default gen_random_uuid(),
    visit_id        uuid not null references visits(id) on delete cascade,
    item_id         uuid not null references items(id) on delete restrict,
    quantity        integer not null check (quantity >= 0),
    created_at      timestamptz not null default now()
);

-- ============================================================
-- Indexes for common lookups / foreign key access patterns
-- ============================================================
create index idx_visits_promoter_id on visits(promoter_id);
create index idx_visits_market_id on visits(market_id);
create index idx_visits_visit_date_time on visits(visit_date_time);
create index idx_sales_details_visit_id on sales_details(visit_id);
create index idx_sales_details_item_id on sales_details(item_id);
