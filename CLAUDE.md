# Sala asistida — guía del proyecto para Claude Code

Este archivo es el contexto completo del proyecto. Leelo entero antes de escribir código.

## 0. Cómo trabajar en este proyecto

**Empezá por la Fase 0** (sección 13). No arranques otra fase hasta que el usuario lo pida.

Reglas de trabajo:

1. **Una fase por vez.** Al terminar una fase, corré y mostrá sus criterios de aceptación, resumí qué hiciste y frená. Esperá que el usuario diga "seguí con la Fase N".
2. **Dentro de una fase, avanzá por tareas chicas**, en el orden en que están listadas. Hacé un commit por tarea terminada.
3. **El usuario está aprendiendo React y TypeScript** (viene de Python, Flask y Firebase). Al cerrar cada fase, explicale en pocas líneas y en español rioplatense: qué archivos creaste, qué hace cada parte importante y cómo probarlo en su celular.
4. **Preguntá antes de** agregar una dependencia que no esté en este archivo, cambiar el modelo de datos o tocar algo de la sección "Principios no negociables".
5. **Para todo lo visual de la app de React, usá el MCP de 21st.dev** (sección 4). No diseñes desde cero un componente que 21st ya tenga.
6. Si algo de este archivo es ambiguo o contradictorio, preguntá en lugar de adivinar.

## 1. Qué es

Sala asistida es una plataforma multi-gimnasio (multi-tenant) para gimnasios de barrio en Argentina. Cada gimnasio la ve como "su propia app":

- Cada máquina tiene una placa con un QR.
- Un socio **sin sesión** que escanea ve el video de técnica de esa máquina, la foto de la traba y cómo regularla.
- Un socio **con sesión** que escanea entra directo a ese ejercicio dentro de su entrenamiento del día, con su última carga precargada, para anotar kilos y repeticiones.
- El socio tiene su rutina (asignada por el profe o armada por él), su historial y su progreso: gráficos, récords y racha.
- El profe y el dueño tienen un panel para gestionar socios y rutinas, y reciben por WhatsApp las fallas que reportan los socios.
- El administrador de la plataforma (superadmin) tiene un panel interno para dar de alta gyms, máquinas y placas, y ver estadísticas de uso.

Toda la interfaz va en **español rioplatense** (vos, escaneá, tocá). Dentro de la app no se cobra nada.

## 2. Principios no negociables

1. **Un solo código, un solo deploy, una sola base de datos.** Nunca una copia por gym. El gym se identifica por el host de la request.
2. **Cada gym se ve 100% propio.** Logo, colores, nombre e ícono del gym en todas las pantallas, en el manifest de la PWA y en las páginas de error. La marca de la plataforma no aparece (como mucho un texto mínimo en Ajustes).
3. **Aislamiento total entre gyms.** No hay listados de gyms ni links entre gyms. La sesión vale solo para el host donde se creó. Toda consulta a la base filtra por `gym_id` del lado del servidor.
4. **Liviano donde importa.** La página pública de una máquina (sin sesión) se genera en el servidor, no carga React y pesa menos de 50 KB de JavaScript, con la imagen de portada del video visible al instante. La app de React se carga recién después del login, con code splitting por pantalla.
5. **Los datos del socio viven en el servidor.** Si se cierra la sesión o cambia de celular, vuelve a entrar con DNI y PIN y tiene todo.
6. **Redirecciones de QR siempre con 302, nunca 301.**
7. **Animaciones con criterio** (detalle en la sección 4).

## 3. Stack

| Capa | Tecnología |
| --- | --- |
| Hosting y backend | Cloudflare Workers (un solo Worker con ruta comodín `*.DOMINIO/*`), framework **Hono**, TypeScript |
| App del socio y paneles | **React + Vite + Tailwind CSS + shadcn/ui + Motion**, TypeScript, servido como static assets del mismo Worker. PWA instalable |
| Componentes y animaciones | **MCP de 21st.dev** (ver sección 4) |
| Vista pública de máquina | **HTML generado en el servidor con Hono JSX**, sin React |
| Base de datos | **Supabase (Postgres)**. El Worker es el único que habla con la base, con la service role key |
| Videos | **Bunny Stream**, con restricción por dominio y sin descarga |
| Imágenes (logos, fotos de trabas) | Supabase Storage o Cloudflare R2 |
| Validación | Zod |
| Tests | Vitest |

`DOMINIO` es una variable de entorno (por ejemplo `misala.app`). Los gyms viven en `<subdominio>.DOMINIO`.

### Por qué el Worker es el único que accede a la base

El login de socios es con DNI + PIN (no con Supabase Auth), así que no hay un JWT de Supabase por socio. Por eso:

- Todas las tablas tienen **Row Level Security activado sin políticas para `anon`** (se deniega todo desde el cliente).
- El frontend nunca habla con Supabase directo: llama a la API del Worker (`/api/...`).
- El Worker resuelve el gym por el host, valida la sesión y siempre agrega `gym_id` (y `socio_id` cuando corresponde) a cada consulta.

Secretos en variables de entorno del Worker, nunca en el código: `SUPABASE_URL`, `SUPABASE_SERVICE_KEY`, `SESSION_SECRET`, `BUNNY_LIBRARY_ID`, `BUNNY_API_KEY`, `DOMINIO`, `SUPERADMIN_EMAIL`, `SUPERADMIN_PASSWORD_HASH`.

## 4. Uso del MCP de 21st.dev

El usuario tiene conectado el MCP de 21st.dev. Genera y busca componentes de React con TypeScript, Tailwind, shadcn/ui y Motion.

### Dónde SÍ usarlo

Para todos los componentes visuales de la app de React. Antes de crear un componente, buscá en 21st uno que sirva y adaptalo:

| Pantalla o pieza | Qué buscar en 21st |
| --- | --- |
| Login con DNI y PIN | Formulario de login, input de PIN de 4 dígitos (tipo OTP) |
| Mi rutina | Lista de ejercicios con estado hecho o pendiente, tabs por día |
| Registro de series | Stepper numérico grande de + y −, botón principal, lista de series |
| Festejo de récord | Confetti o celebración corta, toast o tarjeta destacada |
| Progreso | Tarjetas de métricas, gráfico de línea, número que cuenta hacia arriba (count-up), lista de historial |
| Navegación de la app | Barra inferior de pestañas para mobile |
| Panel del gym y superadmin | Tabla de datos con búsqueda, formularios, diálogos, sidebar, empty states |
| Estados de carga | Skeletons |
| Avisos | Toasts (por ejemplo "Serie guardada", "2 series pendientes de subir") |

### Dónde NO usarlo

- **En la vista pública de máquina** (`/m/:id` sin sesión). Es HTML del servidor, sin React ni Motion. Ahí se escribe a mano con CSS simple.
- **En la lógica de negocio, la API o la base de datos.** 21st es solo para la interfaz.

### Reglas para lo que traigas de 21st

1. **Revisá cada componente antes de usarlo.** Sacá lo que no se use y adaptá los textos al español rioplatense.
2. **Colores siempre del gym.** Nada de colores fijos en los componentes: usá variables CSS (`--gym-primario`, `--gym-acento`) que se cargan según el gym. Revisá que el texto tenga buen contraste sobre los colores de cada gym.
3. **Cuidá el peso.** Si un componente trae una librería pesada nueva, avisale al usuario antes de agregarla. Medí el tamaño del bundle al final de cada fase.
4. **Animaciones:**
   - Cortas: menos de 300 ms en transiciones comunes.
   - Solo con `transform` y `opacity`.
   - Desactivadas si el sistema tiene "reducir movimiento" (`prefers-reduced-motion`): usá `useReducedMotion` de Motion.
   - Las animaciones grandes, como el confetti de un récord, se reservan para ese momento puntual. Nunca en loop.
   - El socio está en el gym, con las manos ocupadas: ninguna animación puede demorar una acción.
5. **Tamaño táctil:** todos los botones de al menos 48 px de alto. La pantalla de registro se tiene que poder usar con una mano.

## 5. Identificación del gym (multi-tenant)

En cada request:

1. Leer el `hostname`.
2. Si termina en `.DOMINIO`, el subdominio es el primer segmento. Buscar en `gyms` por `subdominio`.
3. Si no, buscar en `gyms` por `dominio_propio` (Fase 3).
4. Si no existe o `activo = false`: página 404 neutra, sin ninguna marca.
5. `DOMINIO` sin subdominio no muestra gyms: una página simple o nada.
6. Cachear la fila del gym por 60 segundos.

### Manifest dinámico

`/manifest.webmanifest` se genera por gym: `name`, `short_name`, `theme_color`, `background_color` e íconos (192 y 512 px) del gym. Al guardar la app en la pantalla de inicio, el socio ve el nombre y el logo de su gimnasio.

## 6. Modelo de datos

Todas las tablas tienen RLS activado.

```sql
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

-- Activar RLS en todas las tablas, sin políticas para anon
```

Ejercicios visibles para un socio: `nivel = 'general'`, o (`nivel = 'gym'` y `gym_id` = su gym), o (`nivel = 'personal'` y `socio_id` = él).

## 7. Autenticación y sesiones

### Socios (DNI + PIN)

1. `POST /api/socio/identificar` con `dni`. Si no está en `socios` de ese gym o `activo = false`: "Tu DNI no figura en la lista de socios de [gym]. Consultá en recepción."
2. Si `pin_hash` es null: elegir un PIN de 4 dígitos (dos veces) y guardar el hash.
3. Si ya tiene PIN: pedirlo y verificarlo.
4. Hash con **PBKDF2 (Web Crypto)**, sal por socio y muchas iteraciones. Nunca guardar el PIN en claro.
5. **Límite de intentos:** 5 PIN incorrectos seguidos bloquean ese DNI 15 minutos.
6. Sesión: cookie `HttpOnly; Secure; SameSite=Lax`, **sin atributo `Domain`**, con un token firmado (`gym_id`, `socio_id`, vence a los 180 días). Renovar el vencimiento en cada uso.
7. En cada request, verificar que el `gym_id` del token coincida con el gym del host.
8. Reseteo de PIN: el staff pone `pin_hash = null` y el socio elige uno nuevo en el próximo acceso.

### Staff (profe y dueño)

Email + contraseña (hash PBKDF2), la misma cookie con `rol`. Solo acceden a su gym.

### Superadmin

Panel en `admin.DOMINIO`, con un único usuario configurado por variables de entorno.

## 8. Rutas

### Públicas (en el host del gym)

| Ruta | Qué hace |
| --- | --- |
| `GET /q/:codigo` | Busca la placa, registra un escaneo y redirige 302 a `/m/:maquina_id`. Placa inexistente o sin máquina: 302 a `/` |
| `GET /m/:maquina_id` | Sin sesión: HTML del servidor con video, foto de la traba, ajustes, "Reportar falla" y "Entrar para anotar tus series". Con sesión: abre el registro de ese ejercicio |
| `GET /` | Sin sesión: entrada con el logo del gym ("Socios de [gym]"). Con sesión: Mi rutina |
| `GET /manifest.webmanifest` | Manifest dinámico del gym |

### App del socio (React, con sesión)

`/rutina`, `/ejercicio/:id`, `/progreso` (Fase 2), `/ajustes`.

### API (todo bajo `/api`, JSON, siempre filtrado por el gym del host)

- `POST /api/socio/identificar`, `POST /api/socio/pin`, `POST /api/socio/logout`
- `GET /api/rutina/hoy`
- `GET /api/ejercicio/:id/ultima`
- `POST /api/series` (acepta `client_id`)
- `GET /api/ejercicio/:id/historial`
- `GET /api/ejercicios?buscar=` (nombre y sinónimos, respetando la visibilidad)
- `POST /api/ejercicios` (ejercicio personal)
- `POST /api/fallas`
- `GET /api/progreso/...` (Fase 2)
- Staff: `/api/staff/socios`, `/api/staff/rutinas`, `/api/staff/fallas`
- Superadmin: gyms, máquinas, placas, ejercicios generales, plantillas y estadísticas

## 9. Pantalla de registro (la más importante)

1. Arriba: nombre del ejercicio y, si es una máquina, botón "Ver técnica" (video y foto de la traba).
2. "La vez pasada: 40 kg × 10 · 10 · 8".
3. Por cada serie objetivo: kilos y repeticiones **precargados con los de la vez pasada**, con botones grandes de + y − (kilos de a 2,5, repeticiones de a 1) y "Serie hecha".
4. Al guardar, la serie queda marcada con una animación corta de confirmación y se precarga la siguiente.
5. Según `tipo_registro`: `peso_reps` (kg y reps), `corporal` (reps y lastre opcional) o `tiempo` (segundos).

En la Fase 2 se suman:

- **Sugerencia de sobrecarga:** si en la última sesión completó todas las series con las repeticiones objetivo, mostrar "Próxima vez probá 42,5 kg".
- **Récord:** si la serie supera el máximo estimado histórico, festejo corto (confetti de 21st) y "Nuevo récord en [ejercicio]: 45 kg × 10".

Máximo estimado (Epley): `kg * (1 + reps / 30)`.

## 10. Progreso (Fase 2)

- **Resumen:** entrenamientos del mes (días distintos con al menos una serie) y racha (semanas seguidas con al menos un entrenamiento), con número animado tipo count-up.
- **Récords recientes:** el mejor máximo estimado por ejercicio, con su fecha.
- **Gráfico:** mejor kg por semana del ejercicio elegido.
- **Historial:** series agrupadas por fecha, las más nuevas primero.

```sql
select fecha::date as dia,
       string_agg(kg || '×' || reps, ' · ' order by id) as series,
       max(kg) as mejor
from series
where socio_id = $1 and ejercicio_id = $2
group by dia
order by dia desc
limit 10;
```

## 11. Panel del gym (staff)

Fase 1: lista de socios (buscar, alta, importar CSV con nombre y DNI, activar o desactivar, resetear PIN), asignar una rutina desde plantilla en dos clics y editarla, lista de fallas para marcar como resueltas.

Fase 2: historial y progreso de cada socio, ejercicios y plantillas propias del gym, y socios que registraron al menos un entrenamiento por semana (últimas 8 semanas).

## 12. Panel superadmin y reporte de fallas

**Superadmin:** alta y edición de gyms; máquinas y placas por gym, con generación de los QR en PNG y SVG para imprimir (`https://<subdominio>.DOMINIO/q/<codigo>` con el código corto debajo); biblioteca general de ejercicios con sinónimos y video; plantillas generales; estadísticas de escaneos por gym y por máquina, socios que registran por semana y ejercicios personales más creados.

**Fallas:** el botón "Reportar falla" guarda en `fallas` y abre `https://wa.me/<whatsapp del gym>?text=<mensaje>` con la máquina, la fecha y hora y el comentario. En esta etapa no se usa la API paga de WhatsApp.

## 13. Plan de construcción

### Fase 0 — Base del proyecto (EMPEZÁ ACÁ)

Objetivo: tener el esqueleto funcionando en local, con dos gyms de prueba que se vean distintos.

Tareas, en orden:

1. Crear el proyecto: Worker con Hono y TypeScript, configurado con `wrangler`.
2. Agregar el frontend: React + Vite + Tailwind + shadcn/ui + Motion, servido como static assets del mismo Worker.
3. Comprobar que el MCP de 21st responde: buscá un componente de prueba (por ejemplo un botón) y confirmalo con el usuario.
4. Escribir las migraciones de la sección 6 en `supabase/migrations/`.
5. Datos de prueba (seed): 2 gyms (`fuerzamoreno` y `titanfit`) con colores distintos, 10 ejercicios generales con sinónimos, 5 máquinas y 5 placas por gym, 2 plantillas generales y 5 socios por gym.
6. Resolución del gym por host (sección 5), con caché y 404 neutro.
7. Manifest dinámico por gym.
8. Variables CSS del gym (`--gym-primario`, `--gym-acento`) inyectadas en la página según el host.
9. Configurar Vitest y un primer test de resolución del gym.
10. Un README corto con cómo correrlo en local y cómo cargar las variables de entorno.

**Criterios de aceptación:**

- `fuerzamoreno` y `titanfit` en local muestran cada uno su nombre y sus colores.
- Un subdominio inexistente da un 404 neutro, sin ninguna marca.
- El manifest de cada gym tiene su nombre y sus colores.
- Los tests pasan.

Al terminar: explicale al usuario cómo está organizado el proyecto, qué tiene que crear en Supabase, Cloudflare y Bunny, y frená.

### Fase 1 — MVP para el piloto

Objetivo: lo mínimo para instalarlo en un gym y probar que los socios registran sus entrenamientos.

Tareas, en orden:

1. `/q/:codigo` con registro de escaneo y redirección 302.
2. Vista pública de máquina en HTML del servidor, sin React: video de Bunny, foto de la traba, ajustes y "Reportar falla".
3. Login de socio con DNI y PIN, sesión por host y límite de intentos. Input de PIN desde 21st.
4. Mi rutina: el día de hoy, con ejercicios hechos y pendientes. Barra inferior de navegación desde 21st.
5. Pantalla de registro (sección 9), con el stepper de + y − y la confirmación animada desde 21st.
6. Historial simple por ejercicio.
7. Búsqueda de ejercicios con sinónimos y creación de ejercicio personal.
8. Panel del gym: socios, asignar rutina desde plantilla y fallas. Tabla de datos y formularios desde 21st.
9. Panel superadmin: gyms, máquinas, placas con generación de QR, ejercicios generales, plantillas y estadística de escaneos.
10. Tests de aislamiento entre gyms, login y registro de series.

**Criterios de aceptación:**

- Un socio de `fuerzamoreno` no puede entrar a `titanfit`, ni con la misma cookie ni con su DNI.
- Ninguna respuesta de la API devuelve datos de otro gym (cubierto por tests).
- Escanear una placa sin sesión muestra el video; con sesión abre el registro con la última carga.
- Registrar 3 series y volver a entrar muestra "La vez pasada" con esos valores.
- Cerrar sesión y volver a entrar con DNI y PIN conserva todo el historial.
- La vista pública de máquina pesa menos de 50 KB de JavaScript y no carga React.
- Todos los botones de la app del socio miden al menos 48 px de alto.

### Fase 2 — Progreso y retención

Tareas, en orden:

1. Pantalla de Progreso completa (sección 10): tarjetas de métricas con count-up, gráfico y historial, desde 21st.
2. Sugerencia de sobrecarga en la pantalla de registro.
3. Récord: detección y festejo corto con confetti de 21st.
4. Registro sin conexión: cola en IndexedDB con `client_id`, sincronización automática al volver la señal y el aviso "N series pendientes de subir".
5. Imagen para compartir el récord en historias (1080×1920, con el logo del gym), generada en el celular.
6. Panel del gym: progreso de cada socio y métrica semanal de uso.

**Criterios de aceptación:** los récords y la racha coinciden con cálculos hechos a mano sobre los datos de prueba; una serie guardada sin conexión se sube sola al volver la señal y no se duplica; con "reducir movimiento" activado no hay animaciones.

### Fase 3 — Crecimiento

1. Dominio propio por gym (Cloudflare for SaaS).
2. "Invitá a un amigo": pase de clase de prueba con el nombre del socio.
3. Desafío del mes y tablero de récords del gym, solo con socios que acepten aparecer.

## 14. Convenciones

- TypeScript estricto. Validar todo input de la API con Zod.
- Toda función que lee o escribe la base recibe `gymId` explícito. Nunca confiar en un `gym_id` que venga del cliente.
- Textos de la interfaz en español rioplatense, en un archivo central de textos.
- Accesibilidad: buen contraste sobre los colores de cada gym (calcular texto claro u oscuro según el fondo), labels en todos los campos.
- Videos: miniatura visible primero, reproducción sin sonido con subtítulos, nunca autoplay con sonido.
- Commits chicos y descriptivos.
- No agregar dependencias pesadas sin avisar.

## 15. Fuera de alcance por ahora

- Cobros dentro de la app.
- Apps nativas en tiendas.
- Registro de alimentación y macros.
- Notificaciones push.
