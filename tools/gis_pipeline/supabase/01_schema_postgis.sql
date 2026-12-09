-- ============================================================================
-- Geo Connect ESPOCH - Esquema GIS 2.5D para Supabase (PostgreSQL + PostGIS)
-- Presupuesto: $0 (Plan Free de Supabase)
-- ============================================================================

create extension if not exists postgis;
create extension if not exists pg_trgm;

-- 1. Facultades
create table if not exists public.faculties (
  id text primary key,
  name text not null,
  short_name text not null,
  center_geom geometry(Point, 4326)
);

-- 2. Edificios del campus (huellas 2.5D)
create table if not exists public.buildings (
  id text primary key,
  faculty_id text references public.faculties(id) on delete set null,
  imr_code text,
  name text not null,
  is_fie boolean not null default false,
  area_m2 double precision,
  height_m double precision not null default 7.0,
  base_height_m double precision not null default 0.0,
  geom geometry(Geometry, 4326) not null,
  centroid geometry(Point, 4326) generated always as (st_centroid(geom)) stored
);

create index if not exists idx_buildings_geom on public.buildings using gist (geom);
create index if not exists idx_buildings_name_trgm on public.buildings using gin (name gin_trgm_ops);

-- 3. Pisos por edificio
create table if not exists public.floors (
  id text primary key,
  building_id text not null references public.buildings(id) on delete cascade,
  level_index integer not null,
  label text not null,
  unique (building_id, level_index)
);

-- 4. Espacios interiores (aulas, laboratorios, baños, oficinas, gradas)
create table if not exists public.spaces (
  id text primary key,
  building_id text not null references public.buildings(id) on delete cascade,
  floor_level integer not null,
  floor_label text not null,
  imr_code text,
  name text not null,
  category text not null default 'servicio',
  height_m double precision not null default 3.2,
  base_height_m double precision not null default 0.0,
  geom geometry(Polygon, 4326) not null,
  centroid geometry(Point, 4326) generated always as (st_centroid(geom)) stored
);

create index if not exists idx_spaces_geom on public.spaces using gist (geom);
create index if not exists idx_spaces_building_floor on public.spaces (building_id, floor_level);
create index if not exists idx_spaces_name_trgm on public.spaces using gin (name gin_trgm_ops);

-- Lectura pública (solo lectura para la app móvil)
alter table public.faculties enable row level security;
alter table public.buildings enable row level security;
alter table public.floors enable row level security;
alter table public.spaces enable row level security;

drop policy if exists "Public read faculties" on public.faculties;
create policy "Public read faculties" on public.faculties for select using (true);

drop policy if exists "Public read buildings" on public.buildings;
create policy "Public read buildings" on public.buildings for select using (true);

drop policy if exists "Public read floors" on public.floors;
create policy "Public read floors" on public.floors for select using (true);

drop policy if exists "Public read spaces" on public.spaces;
create policy "Public read spaces" on public.spaces for select using (true);

-- ============================================================================
-- RPCs para MapLibre GL (devuelven FeatureCollection GeoJSON listo para pintar)
-- ============================================================================

create or replace function public.get_campus_geojson()
returns jsonb
language sql
stable
as $$
  select jsonb_build_object(
    'type', 'FeatureCollection',
    'features', coalesce(jsonb_agg(
      jsonb_build_object(
        'type', 'Feature',
        'properties', jsonb_build_object(
          'id', b.id,
          'imr_code', b.imr_code,
          'name', b.name,
          'is_fie', b.is_fie,
          'area_m2', b.area_m2,
          'height_m', b.height_m,
          'base_height_m', b.base_height_m
        ),
        'geometry', st_asgeojson(b.geom)::jsonb
      )
    ), '[]'::jsonb)
  )
  from public.buildings b;
$$;

create or replace function public.get_building_floor_geojson(
  p_building_id text,
  p_floor_level integer
)
returns jsonb
language sql
stable
as $$
  select jsonb_build_object(
    'type', 'FeatureCollection',
    'features', coalesce(jsonb_agg(
      jsonb_build_object(
        'type', 'Feature',
        'properties', jsonb_build_object(
          'id', s.id,
          'building_id', s.building_id,
          'imr_code', s.imr_code,
          'floor', s.floor_level,
          'floor_label', s.floor_label,
          'name', s.name,
          'category', s.category,
          'height_m', s.height_m,
          'base_height_m', s.base_height_m,
          'centroid_lon', st_x(s.centroid),
          'centroid_lat', st_y(s.centroid)
        ),
        'geometry', st_asgeojson(s.geom)::jsonb
      )
    ), '[]'::jsonb)
  )
  from public.spaces s
  where s.building_id = p_building_id
    and s.floor_level = p_floor_level;
$$;

create or replace function public.search_spaces(p_query text)
returns table (
  id text,
  name text,
  category text,
  building_id text,
  floor_level integer,
  floor_label text,
  lon double precision,
  lat double precision,
  score real
)
language sql
stable
as $$
  select
    s.id,
    s.name,
    s.category,
    s.building_id,
    s.floor_level,
    s.floor_label,
    st_x(s.centroid) as lon,
    st_y(s.centroid) as lat,
    similarity(s.name, p_query) as score
  from public.spaces s
  where s.name ilike '%' || p_query || '%'
     or similarity(s.name, p_query) > 0.15
  order by (s.name ilike '%' || p_query || '%') desc, score desc, s.name asc
  limit 20;
$$;
