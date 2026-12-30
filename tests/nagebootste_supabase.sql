-- =====================================================================
-- nagebootste_supabase.sql — ALLEEN voor de automatische controle
-- =====================================================================
-- Voer dit NOOIT uit in Supabase (niet in DEV en niet in PROD).
--
-- Wat doet dit bestand?
--   GitHub begint bij elke controle met een lege database. Daar zit niet in
--   wat Supabase er zelf in zet: de rollen, het inloggen, de fotomap en het
--   versturen van een seintje. Dit bestand bootst dat na, net genoeg voor
--   onze SQL-bestanden. Er gaat nooit een mail of seintje echt weg.
--
-- Gebruikt een nieuw SQL-bestand iets anders van Supabase? Dan stopt de
-- controle met een foutmelding en moet het er hier bij.
-- =====================================================================

-- De rollen: niet ingelogd, ingelogd, en de Edge Functions
create role anon;
create role authenticated;
create role service_role bypassrls;

-- Net als in Supabase mag elke rol een nieuwe functie aanroepen, tot ons
-- SQL-bestand dat verbiedt. Zo valt een vergeten "revoke" hier ook op.
-- Voor tabellen geven we niets vanzelf: dan valt een vergeten GRANT op.
grant usage on schema public to anon, authenticated, service_role;
alter default privileges in schema public
  grant execute on functions to anon, authenticated, service_role;

-- Inloggen: auth.uid() = wie is er ingelogd
create schema auth;
grant usage on schema auth to anon, authenticated, service_role;
create table auth.users (id uuid primary key default gen_random_uuid(), email text);
create function auth.uid() returns uuid language sql stable as $$
  select (nullif(current_setting('request.jwt.claims', true), '')::json ->> 'sub')::uuid
$$;

-- De fotomap (alleen de lijst met namen, geen echte foto's)
create schema storage;
grant usage on schema storage to anon, authenticated, service_role;
create table storage.buckets (
  id text primary key, name text, public boolean,
  file_size_limit bigint, allowed_mime_types text[]
);
create table storage.objects (
  id uuid primary key default gen_random_uuid(), bucket_id text, name text,
  created_at timestamptz default now(), owner uuid, owner_id text, metadata jsonb
);
alter table storage.objects enable row level security;
grant all on storage.objects, storage.buckets to anon, authenticated, service_role;
create function storage.foldername(name text) returns text[] language sql immutable as $$
  select string_to_array(regexp_replace(name, '/[^/]*$', ''), '/')
$$;

-- Seintjes naar een Edge Function (pg_net): alleen opschrijven, niet versturen
create schema net;
create table net.http_request_queue (id bigserial primary key, url text, body jsonb, headers jsonb);
create function net.http_post(
  url text, body jsonb default '{}', params jsonb default '{}',
  headers jsonb default '{}', timeout_milliseconds integer default 5000
) returns bigint language sql as $$
  insert into net.http_request_queue (url, body, headers) values (url, body, headers) returning id
$$;
