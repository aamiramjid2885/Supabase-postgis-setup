
# Supabase + PostGIS Trial (Events + Nearby RPC)

A tiny, reproducible setup to create an `events` table with PostGIS geography, seed ~20 rows, and expose one RPC: `rpc_nearby_events(lat, lng, radius_km)`.

## 0) Prereqs
- Supabase account + new project created
- Keep these two values handy from **Project Settings → API**:
  - `SUPABASE_URL`
  - `SUPABASE_ANON_KEY`

## 1) Enable PostGIS + create schema
1. In the **SQL Editor** (Database → SQL), run the contents of [`setup.sql`](./setup.sql).  
   This will:
   - Enable `postgis` + `pgcrypto`
   - Create `public.events` with `geom` computed from `lat/lng`
   - Add a GiST index on `geom`
   - Seed ~20 rows
   - Create the `rpc_nearby_events` function
   - Grant execute on the RPC to `anon` and `authenticated` roles


## 2) Query the RPC (SQL)
```sql
select * from public.rpc_nearby_events(51.5074, -0.1278, 50);
```

## 3) Query the RPC (curl via PostgREST)
Export your project credentials:
```bash
export SUPABASE_URL="https://YOUR-PROJECT-REF.supabase.co"
export SUPABASE_ANON_KEY="YOUR_ANON_KEY"
```

Call the RPC endpoint:
```bash
curl -s -X POST "$SUPABASE_URL/rest/v1/rpc/rpc_nearby_events"   -H "apikey: $SUPABASE_ANON_KEY"   -H "Authorization: Bearer $SUPABASE_ANON_KEY"   -H "Content-Type: application/json"   -d '{"lat":51.5074,"lng":-0.1278,"radius_km":50}'
```

You should see JSON of nearby events with `distance_km` sorted ascending.

## 4) Repo structure
```
supabase-postgis-trial/
├── setup.sql       # one-shot SQL to create extensions, table, index, seed and RPC
├── README.md       # this file
└── scripts/
    └── test_rpc.ps1  # you can run this in Windows PowerShell to test the RPC
```

## 5) Alternative RPC Usage Examples

### Windows CMD Example
```cmd
curl -X POST "https://YOUR_SUPABASE_URL/rest/v1/rpc/rpc_nearby_events" ^
  -H "apikey: YOUR_ANON_KEY" ^
  -H "Authorization: Bearer YOUR_ANON_KEY" ^
  -H "Content-Type: application/json" ^
  -d "{\"lat\": 51.5074, \"lng\": -0.1278, \"radius_km\": 50}"
```

### Single Line Version
```bash
curl -X POST "https://YOUR_SUPABASE_URL/rest/v1/rpc/rpc_nearby_events" -H "apikey: YOUR_ANON_KEY" -H "Authorization: Bearer YOUR_ANON_KEY" -H "Content-Type: application/json" -d "{\"lat\": 51.5074, \"lng\": -0.1278, \"radius_km\": 50}"
```

### Windows PowerShell Example
```powershell
Invoke-RestMethod -Uri "https://YOUR_SUPABASE_URL/rest/v1/rpc/rpc_nearby_events" `
  -Method Post `
  -Headers @{
    "apikey" = "YOUR_ANON_KEY"
    "Authorization" = "Bearer YOUR_ANON_KEY"
    "Content-Type" = "application/json"
  } `
  -Body '{"lat": 51.5074, "lng": -0.1278, "radius_km": 500}'
```

Example output:
```
Invoke-RestMethod -Uri "https://osebahkzfsamqjmmyojg.supabase.co/rest/v1/rpc/rpc_nearby_events" -Method Post -Headers @{"apikey"="eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im9zZWJhaGt6ZnNhbXFqbW15b2pnIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTY1Nzg1MTUsImV4cCI6MjA3MjE1NDUxNX0.0bUNWgJZQAEXjWHIuX38YXGkdY89ItRLRELd567Cs3Q";"Authorization"="Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im9zZWJhaGt6ZnNhbXFqbW15b2pnIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTY1Nzg1MTUsImV4cCI6MjA3MjE1NDUxNX0.0bUNWgJZQAEXjWHIuX38YXGkdY89ItRLRELd567Cs3Q";"Content-Type"="application/json"} -Body '{"lat": 51.5074, "lng": -0.1278, "radius_km": 500}'


id          : 00000000-0000-0000-0000-000000000001
name        : London Tech Meetup
lat         : 51.507400
lng         : -0.127800
distance_km : 0

id          : 00000000-0000-0000-0000-000000000002
name        : Paris Food Fest
lat         : 48.856600
lng         : 2.352200
distance_km : 343.923

and to add an envetn we have 
 Invoke-RestMethod -Uri "https://osebahkzfsamqjmmyojg.supabase.co/rest/v1/events" -Method Post -Headers @{"apikey"="eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im9zZWJhaGt6ZnNhbXFqbW15b2pnIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTY1Nzg1MTUsImV4cCI6MjA3MjE1NDUxNX0.0bUNWgJZQAEXjWHIuX38YXGkdY89ItRLRELd567Cs3Q";"Authorization"="Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im9zZWJhaGt6ZnNhbXFqbW15b2pnIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTY1Nzg1MTUsImV4cCI6MjA3MjE1NDUxNX0.0bUNWgJZQAEXjWHIuX38YXGkdY89ItRLRELd567Cs3Q";"Content-Type"="application/json"} -Body '[{"name":"Miami Beach Festival","lat":25.7617,"lng":-80.1918},{"name":"Chicago Winter Market","lat":41.8781,"lng":-87.6298}]'
```

**Security note**: For a production app, enable RLS and write explicit policies. For this trial, the RPC has EXECUTE grants for `anon`/`authenticated` so you can call it with the anon key.

### AI Tool Awareness
**Google Earth AI**
Released or updated on July 30, 2025, Google Earth AI is a collection of geospatial AI models and datasets designed 
to tackle global challenges like weather prediction, flood forecasting, and wildfire detection. It also provides 
insights for urban planning and public health. This technology leverages machine learning on vast amounts of 
satellite imagery and geographical data to offer predictive and analytical capabilities.

For a company like GowhereWhen.com, which focuses on events and travel, Google Earth AI could be a powerful tool.
 It could enhance their platform by providing real-time, location-based insights. For example, the tool could 
 predict local weather conditions or potential traffic issues for upcoming events, allowing GowhereWhen.com to 
 provide more valuable information to its users. It could also analyze urban mobility patterns to suggest optimal 
 locations for future events or identify areas with high foot traffic.

An AI briefing agency could use Google Earth AI for strategic analysis and predictive intelligence. By integrating 
the models for flood forecasting or wildfire detection, the agency could produce detailed risk assessments and 
alerts for clients with assets in specific regions. The urban planning models could be used to analyze population 
shifts or infrastructure development, providing a comprehensive "briefing" on the state of a particular city or 
area. This would allow the agency to deliver proactive, data-driven insights rather than just reactive reports.
