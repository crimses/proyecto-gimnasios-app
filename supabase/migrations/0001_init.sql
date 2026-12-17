create table gyms (
  id bigint generated always as identity primary key,
  nombre text not null,
  subdominio text unique not null,
  dominio_propio text unique,
  logo_url text,
  color_primario text default '#14181F',
  color_acento text default '#C6F432',
  whatsapp text,
  activo boolean default true,
  created_at timestamptz default now()
);

create table staff (
  id bigint generated always as identity primary key,
  gym_id bigint references gyms(id) not null,
  nombre text not null,
  email text not null,
  password_hash text not null,
  rol text not null check (rol in ('duenio','profe')),
  activo boolean default true,
  created_at timestamptz default now(),
  unique (gym_id, email)
);

create table socios (
  id bigint generated always as identity primary key,
  gym_id bigint references gyms(id) not null,
  nombre text not null,
  dni text not null,
  pin_hash text,                            -- null hasta el primer acceso
  intentos_fallidos int default 0,
  bloqueado_hasta timestamptz,
  activo boolean default true,
  created_at timestamptz default now(),
  unique (gym_id, dni)
);

create table ejercicios (
  id bigint generated always as identity primary key,
  nivel text not null check (nivel in ('general','gym','personal')),
  gym_id bigint references gyms(id),
  socio_id bigint references socios(id),
  nombre text not null,
  sinonimos text[] default '{}',
  grupo_muscular text,
  tipo_registro text not null default 'peso_reps'
    check (tipo_registro in ('peso_reps','corporal','tiempo')),
  video_id text,
  musculos text,
  created_at timestamptz default now()
);

create table maquinas (
  id bigint generated always as identity primary key,
  gym_id bigint references gyms(id) not null,
  ejercicio_id bigint references ejercicios(id) not null,
  nombre text not null,
  foto_traba_url text,
  ajustes text[] default '{}',
  activa boolean default true,
  created_at timestamptz default now()
);

create table placas (
  id bigint generated always as identity primary key,
  gym_id bigint references gyms(id) not null,
  codigo text not null,
  maquina_id bigint references maquinas(id),
  activa boolean default true,
  created_at timestamptz default now(),
  unique (gym_id, codigo)
);

create table plantillas (
  id bigint generated always as identity primary key,
  gym_id bigint references gyms(id),        -- null = plantilla general
  nombre text not null,
  created_at timestamptz default now()
);

create table plantilla_ejercicios (
  id bigint generated always as identity primary key,
  plantilla_id bigint references plantillas(id) on delete cascade,
  dia int not null,
  orden int not null,
  ejercicio_id bigint references ejercicios(id) not null,
  series int not null default 3,
  reps_objetivo text not null default '10'
);

create table rutinas (
  id bigint generated always as identity primary key,
  gym_id bigint references gyms(id) not null,
  socio_id bigint references socios(id) not null,
  nombre text not null,
  activa boolean default true,
  asignada_por bigint references staff(id),
  created_at timestamptz default now()
);

create table rutina_ejercicios (
  id bigint generated always as identity primary key,
  rutina_id bigint references rutinas(id) on delete cascade,
  dia int not null,
  orden int not null,
  ejercicio_id bigint references ejercicios(id) not null,
  series int not null default 3,
  reps_objetivo text not null default '10'
);

create table series (
  id bigint generated always as identity primary key,
  gym_id bigint references gyms(id) not null,
  socio_id bigint references socios(id) not null,
  ejercicio_id bigint references ejercicios(id) not null,
  fecha timestamptz not null default now(),
  kg numeric(6,2),
  reps int,
  segundos int,
  client_id uuid unique,
  created_at timestamptz default now()
);
create index on series (socio_id, ejercicio_id, fecha desc);

create table escaneos (
  id bigint generated always as identity primary key,
  gym_id bigint references gyms(id) not null,
  placa_id bigint references placas(id),
  socio_id bigint references socios(id),
  fecha timestamptz default now()
);

create table fallas (
  id bigint generated always as identity primary key,
  gym_id bigint references gyms(id) not null,
  maquina_id bigint references maquinas(id) not null,
  socio_id bigint references socios(id),
  comentario text,
  resuelta boolean default false,
  fecha timestamptz default now()
);

-- RLS activado en todas las tablas, sin políticas para "anon": el cliente
-- nunca habla con Supabase directo, todo pasa por el Worker con la service
-- role key (ver sección 3 de CLAUDE.md).
alter table gyms enable row level security;
alter table staff enable row level security;
alter table socios enable row level security;
alter table ejercicios enable row level security;
alter table maquinas enable row level security;
alter table placas enable row level security;
alter table plantillas enable row level security;
alter table plantilla_ejercicios enable row level security;
alter table rutinas enable row level security;
alter table rutina_ejercicios enable row level security;
alter table series enable row level security;
alter table escaneos enable row level security;
alter table fallas enable row level security;
