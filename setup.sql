-- Run this in Supabase SQL Editor (SQL -> New query) on a new project.

-- 1) Enable required extensions
create extension if not exists postgis;
create extension if not exists pgcrypto;

-- 2) Schema: events table with generated geography point from lat/lng
create table if not exists public.events (
  id  uuid primary key default gen_random_uuid(),
  name text not null,
  lat numeric(9,6),
  lng numeric(9,6),
  geom geography(Point,4326) generated always as (
    ST_SetSRID(ST_MakePoint(lng::double precision, lat::double precision), 4326)::geography
  ) stored
);

-- 3) Spatial index on geography column
create index if not exists events_geom_gist on public.events using gist (geom);

-- 4) Seed ~20 rows (safe to re-run: uses ON CONFLICT DO NOTHING with a fixed id)
insert into public.events (id, name, lat, lng) values
  ('00000000-0000-0000-0000-000000000001','London Tech Meetup',51.507400,-0.127800),
  ('00000000-0000-0000-0000-000000000002','Paris Food Fest',48.856600,2.352200),
  ('00000000-0000-0000-0000-000000000003','New York Marathon Warmup',40.712800,-74.006000),
  ('00000000-0000-0000-0000-000000000004','Tokyo Jazz Night',35.689500,139.691700),
  ('00000000-0000-0000-0000-000000000005','Sydney Surf Expo',-33.868800,151.209300),
  ('00000000-0000-0000-0000-000000000006','Dubai Desert Fest',25.204800,55.270800),
  ('00000000-0000-0000-0000-000000000007','Karachi Startup Talk',24.860700,67.001100),
  ('00000000-0000-0000-0000-000000000008','Lahore Art Walk',31.520400,74.358700),
  ('00000000-0000-0000-0000-000000000009','Istanbul Bazaar Bash',41.008200,28.978400),
  ('00000000-0000-0000-0000-000000000010','Berlin Film Meetup',52.520000,13.405000),
  ('00000000-0000-0000-0000-000000000011','Rome Foodie Tour',41.902800,12.496400),
  ('00000000-0000-0000-0000-000000000012','Barcelona Night Run',41.387400,2.168600),
  ('00000000-0000-0000-0000-000000000013','San Francisco Hack Night',37.774900,-122.419400),
  ('00000000-0000-0000-0000-000000000014','Los Angeles Indie Games',34.052200,-118.243700),
  ('00000000-0000-0000-0000-000000000015','Toronto Startup Pitch',43.653200,-79.383200),
  ('00000000-0000-0000-0000-000000000016','Mexico City Music Jam',19.432600,-99.133200),
  ('00000000-0000-0000-0000-000000000017','São Paulo Street Fest',-23.550500,-46.633300),
  ('00000000-0000-0000-0000-000000000018','Johannesburg Coffee Crawl',-26.204100,28.047300),
  ('00000000-0000-0000-0000-000000000019','Singapore Food Crawl',1.352100,103.819800),
  ('00000000-0000-0000-0000-000000000020','Seoul K-Pop Meetup',37.566500,126.978000)
on conflict (id) do nothing;

-- 5) RPC: nearby events within radius, sorted by distance (km)
create or replace function public.rpc_nearby_events(lat float8, lng float8, radius_km float8)
returns table (
  id uuid,
  name text,
  lat numeric(9,6),
  lng numeric(9,6),
  distance_km double precision
)
language sql
stable
as $$
  with params as (
    select ST_SetSRID(ST_MakePoint(lng, lat),4326)::geography as pt,
           radius_km * 1000.0 as radius_m
  )
  select e.id, e.name, e.lat, e.lng,
         round((ST_Distance(e.geom, p.pt) / 1000.0)::numeric, 3) as distance_km
  from public.events e
  cross join params p
  where ST_DWithin(e.geom, p.pt, p.radius_m)
  order by ST_Distance(e.geom, p.pt);
$$;

-- 6) Permissions (allow both anon & authenticated to call the RPC)
grant usage on schema public to anon, authenticated;
grant execute on function public.rpc_nearby_events(float8, float8, float8) to anon, authenticated;



-- -- Quick sanity test (run in SQL editor):
-- select * from public.rpc_nearby_events(51.5074, -0.1278, 50);

