# Sala asistida

Plataforma multi-gimnasio para gimnasios de barrio en Argentina. Ver [CLAUDE.md](./CLAUDE.md) para la guía completa del proyecto (stack, modelo de datos, plan de construcción por fases).

Un solo Cloudflare Worker (Hono) sirve la API, las páginas públicas (server-rendered) y los static assets del frontend (React + Vite).

## Cómo correrlo en local

### 1. Instalar dependencias

```bash
npm install
```

### 2. Crear el proyecto en Supabase

1. Creá un proyecto en [supabase.com](https://supabase.com).
2. Corré las migraciones de `supabase/migrations/` contra ese proyecto (desde el SQL Editor del panel, pegando el contenido de `0001_init.sql`, o con la Supabase CLI si la tenés instalada).
3. Cargá los datos de prueba pegando y corriendo `supabase/seed.sql`.
4. Copiá la `Project URL` y la `service_role key` (Settings → API).

### 3. Variables de entorno

```bash
cp .dev.vars.example .dev.vars
```

Completá `.dev.vars` con la URL y la service role key de Supabase. Para desarrollo local dejá `DOMINIO=localhost`.

`.dev.vars` nunca se sube al repo (está en `.gitignore`): ahí van los secretos.

### 4. Resolver los subdominios de prueba

Como cada gym vive en `<subdominio>.DOMINIO`, en local necesitás que `fuerzamoreno.localhost` y `titanfit.localhost` apunten a tu máquina. Agregá estas líneas a:

`C:\Windows\System32\drivers\etc\hosts` (como administrador):

```
127.0.0.1 fuerzamoreno.localhost
127.0.0.1 titanfit.localhost
```

### 5. Levantar el servidor de desarrollo

```bash
npm run dev
```

Entrá a `http://fuerzamoreno.localhost:5173` y a `http://titanfit.localhost:5173`: cada uno tiene que mostrar su propio nombre y sus propios colores. Un subdominio que no existe en la base (por ejemplo `http://otracosa.localhost:5173`) tiene que mostrar un 404 neutro.

## Otros comandos

```bash
npm run typecheck   # chequea tipos del Worker y del frontend
npm test            # corre los tests (Vitest)
npm run build       # build de producción (Worker + frontend)
npm run deploy      # build + wrangler deploy
```

## Qué falta para desplegar

- Una cuenta de Cloudflare (Workers) para `wrangler deploy` y, más adelante, el dominio propio (`DOMINIO`).
- Una cuenta de Bunny Stream para alojar los videos de técnica (Fase 1).
