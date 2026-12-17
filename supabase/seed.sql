-- Datos de prueba para desarrollo local (Fase 0).
-- Pensado para correr una sola vez sobre una base recién migrada.

-- 1. Gyms -------------------------------------------------------------
insert into gyms (nombre, subdominio, color_primario, color_acento, whatsapp) values
  ('Fuerza Moreno', 'fuerzamoreno', '#14181F', '#C6F432', '5491122334455'),
  ('Titan Fit',      'titanfit',     '#7C2D12', '#38BDF8', '5491166778899');

-- 2. Ejercicios generales (visibles para todos los gyms) --------------
insert into ejercicios (nivel, nombre, sinonimos, grupo_muscular, tipo_registro) values
  ('general', 'Press de banca',         '{"bench press","press plano"}',        'pecho',    'peso_reps'),
  ('general', 'Sentadilla',             '{"squat","sentadilla libre"}',          'piernas',  'peso_reps'),
  ('general', 'Peso muerto',            '{"deadlift"}',                          'espalda',  'peso_reps'),
  ('general', 'Dominadas',              '{"pull up","pull-ups","chin up"}',      'espalda',  'corporal'),
  ('general', 'Remo con barra',         '{"bent over row","remo libre"}',        'espalda',  'peso_reps'),
  ('general', 'Press militar',          '{"press de hombro","overhead press"}',  'hombros',  'peso_reps'),
  ('general', 'Curl de bíceps',         '{"biceps curl","curl con barra"}',      'brazos',   'peso_reps'),
  ('general', 'Extensión de tríceps',   '{"triceps extension","press frances"}', 'brazos',   'peso_reps'),
  ('general', 'Plancha',                '{"plank"}',                             'core',     'tiempo'),
  ('general', 'Zancadas',               '{"lunges","estocadas"}',                'piernas',  'peso_reps');

-- 3. Máquinas y placas por gym -----------------------------------------
-- Fuerza Moreno
insert into maquinas (gym_id, ejercicio_id, nombre, ajustes) values
  ((select id from gyms where subdominio = 'fuerzamoreno'), (select id from ejercicios where nombre = 'Press de banca'),       'Press de banca',       '{"Banco: altura 2"}'),
  ((select id from gyms where subdominio = 'fuerzamoreno'), (select id from ejercicios where nombre = 'Press militar'),        'Press militar',        '{"Asiento: altura 3"}'),
  ((select id from gyms where subdominio = 'fuerzamoreno'), (select id from ejercicios where nombre = 'Remo con barra'),       'Remo sentado',         '{"Apoyapiés: posición 2"}'),
  ((select id from gyms where subdominio = 'fuerzamoreno'), (select id from ejercicios where nombre = 'Extensión de tríceps'), 'Extensión de tríceps', '{"Polea: alta"}'),
  ((select id from gyms where subdominio = 'fuerzamoreno'), (select id from ejercicios where nombre = 'Curl de bíceps'),       'Curl de bíceps',       '{"Banco: inclinación 1"}');

insert into placas (gym_id, codigo, maquina_id) values
  ((select id from gyms where subdominio = 'fuerzamoreno'), 'FM-01', (select id from maquinas where nombre = 'Press de banca'       and gym_id = (select id from gyms where subdominio = 'fuerzamoreno'))),
  ((select id from gyms where subdominio = 'fuerzamoreno'), 'FM-02', (select id from maquinas where nombre = 'Press militar'        and gym_id = (select id from gyms where subdominio = 'fuerzamoreno'))),
  ((select id from gyms where subdominio = 'fuerzamoreno'), 'FM-03', (select id from maquinas where nombre = 'Remo sentado'         and gym_id = (select id from gyms where subdominio = 'fuerzamoreno'))),
  ((select id from gyms where subdominio = 'fuerzamoreno'), 'FM-04', (select id from maquinas where nombre = 'Extensión de tríceps' and gym_id = (select id from gyms where subdominio = 'fuerzamoreno'))),
  ((select id from gyms where subdominio = 'fuerzamoreno'), 'FM-05', (select id from maquinas where nombre = 'Curl de bíceps'       and gym_id = (select id from gyms where subdominio = 'fuerzamoreno')));

-- Titan Fit
insert into maquinas (gym_id, ejercicio_id, nombre, ajustes) values
  ((select id from gyms where subdominio = 'titanfit'), (select id from ejercicios where nombre = 'Press de banca'),       'Press de banca',       '{"Banco: altura 1"}'),
  ((select id from gyms where subdominio = 'titanfit'), (select id from ejercicios where nombre = 'Sentadilla'),           'Sentadilla guiada',    '{"Rango: medio"}'),
  ((select id from gyms where subdominio = 'titanfit'), (select id from ejercicios where nombre = 'Remo con barra'),       'Remo sentado',         '{"Apoyapiés: posición 1"}'),
  ((select id from gyms where subdominio = 'titanfit'), (select id from ejercicios where nombre = 'Press militar'),        'Press militar',        '{"Asiento: altura 2"}'),
  ((select id from gyms where subdominio = 'titanfit'), (select id from ejercicios where nombre = 'Extensión de tríceps'), 'Extensión de tríceps', '{"Polea: baja"}');

insert into placas (gym_id, codigo, maquina_id) values
  ((select id from gyms where subdominio = 'titanfit'), 'TF-01', (select id from maquinas where nombre = 'Press de banca'       and gym_id = (select id from gyms where subdominio = 'titanfit'))),
  ((select id from gyms where subdominio = 'titanfit'), 'TF-02', (select id from maquinas where nombre = 'Sentadilla guiada'    and gym_id = (select id from gyms where subdominio = 'titanfit'))),
  ((select id from gyms where subdominio = 'titanfit'), 'TF-03', (select id from maquinas where nombre = 'Remo sentado'         and gym_id = (select id from gyms where subdominio = 'titanfit'))),
  ((select id from gyms where subdominio = 'titanfit'), 'TF-04', (select id from maquinas where nombre = 'Press militar'        and gym_id = (select id from gyms where subdominio = 'titanfit'))),
  ((select id from gyms where subdominio = 'titanfit'), 'TF-05', (select id from maquinas where nombre = 'Extensión de tríceps' and gym_id = (select id from gyms where subdominio = 'titanfit')));

-- 4. Plantillas generales ----------------------------------------------
insert into plantillas (gym_id, nombre) values
  (null, 'Full body 3 días'),
  (null, 'Push / Pull / Legs');

insert into plantilla_ejercicios (plantilla_id, dia, orden, ejercicio_id, series, reps_objetivo) values
  ((select id from plantillas where nombre = 'Full body 3 días'), 1, 1, (select id from ejercicios where nombre = 'Sentadilla'),     3, '10'),
  ((select id from plantillas where nombre = 'Full body 3 días'), 1, 2, (select id from ejercicios where nombre = 'Press de banca'), 3, '10'),
  ((select id from plantillas where nombre = 'Full body 3 días'), 1, 3, (select id from ejercicios where nombre = 'Remo con barra'), 3, '10'),
  ((select id from plantillas where nombre = 'Full body 3 días'), 2, 1, (select id from ejercicios where nombre = 'Peso muerto'),    3, '8'),
  ((select id from plantillas where nombre = 'Full body 3 días'), 2, 2, (select id from ejercicios where nombre = 'Press militar'),  3, '10'),
  ((select id from plantillas where nombre = 'Push / Pull / Legs'), 1, 1, (select id from ejercicios where nombre = 'Press de banca'),       4, '8'),
  ((select id from plantillas where nombre = 'Push / Pull / Legs'), 1, 2, (select id from ejercicios where nombre = 'Press militar'),        3, '10'),
  ((select id from plantillas where nombre = 'Push / Pull / Legs'), 1, 3, (select id from ejercicios where nombre = 'Extensión de tríceps'), 3, '12'),
  ((select id from plantillas where nombre = 'Push / Pull / Legs'), 2, 1, (select id from ejercicios where nombre = 'Dominadas'),            3, '8'),
  ((select id from plantillas where nombre = 'Push / Pull / Legs'), 2, 2, (select id from ejercicios where nombre = 'Remo con barra'),       3, '10'),
  ((select id from plantillas where nombre = 'Push / Pull / Legs'), 2, 3, (select id from ejercicios where nombre = 'Curl de bíceps'),       3, '12'),
  ((select id from plantillas where nombre = 'Push / Pull / Legs'), 3, 1, (select id from ejercicios where nombre = 'Sentadilla'),           4, '8'),
  ((select id from plantillas where nombre = 'Push / Pull / Legs'), 3, 2, (select id from ejercicios where nombre = 'Zancadas'),             3, '12');

-- 5. Socios por gym -------------------------------------------------------
insert into socios (gym_id, nombre, dni) values
  ((select id from gyms where subdominio = 'fuerzamoreno'), 'Lucía Fernández',  '30111222'),
  ((select id from gyms where subdominio = 'fuerzamoreno'), 'Mateo Giménez',    '31222333'),
  ((select id from gyms where subdominio = 'fuerzamoreno'), 'Sofía Acosta',     '32333444'),
  ((select id from gyms where subdominio = 'fuerzamoreno'), 'Bruno Medina',     '33444555'),
  ((select id from gyms where subdominio = 'fuerzamoreno'), 'Valentina Rojas',  '34555666'),
  ((select id from gyms where subdominio = 'titanfit'), 'Nicolás Suárez',   '35666777'),
  ((select id from gyms where subdominio = 'titanfit'), 'Camila Torres',    '36777888'),
  ((select id from gyms where subdominio = 'titanfit'), 'Agustín Herrera',  '37888999'),
  ((select id from gyms where subdominio = 'titanfit'), 'Martina Luna',     '38999000'),
  ((select id from gyms where subdominio = 'titanfit'), 'Tomás Ibáñez',     '39000111');
