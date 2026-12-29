-- APLICADO el 2026-12-28 con aprobación de Brayan. Respaldo: tabla respaldo_exercises_20261228.
-- 1) Movilidad/blindaje por tiempo donde el video sostiene la posición. Tiempos = los de El Reino (tiempos_movilidad),
--    salvo el giro de columna (nuevo, 30 s por lado). Se identifica por video, no por nombre.
-- 2) Nombres que no correspondían al video. 3) Cierre completo en lugar del provisional.
-- Las filas de "Recuperación muscular" NO se borran (tienen historial en exercise_completions).
begin;

create temp table t_ses on commit drop as
  select distinct s.id, s.session_type ilike 'Recuperaci%' as recup
  from plantilla_tarjetas t join sessions s on s.id = t.session_id;

-- Respaldo para volver atrás
create table if not exists respaldo_exercises_20261228 as
  select e.* from exercises e where e.session_id in (select id from t_ses) and e.bloque in (2,5);
alter table respaldo_exercises_20261228 enable row level security; -- sin políticas: nadie la lee desde la app

with n(vid, reps, nombre) as (values
  ('-XUiffVYMZA', '30 s x lado · suave',   'Giro de columna acostado'),
  ('ByWXnJy9l3s', '30 s x lado · suave',   null),
  ('uCszPKmZr8Q', '45 s x lado · suave',   null),
  ('B6HmWp7O_Ac', '45 s x lado · suave',   null),
  ('lrS1Nchm91M', '60 s · suave',          null),
  ('f5JYgOawcaM', '60 s · suave',          null),
  ('sKVd-J1hwdU', '60 s · suave',          null),
  ('VM6iWR82RXw', '45 s · suave',          'Giro de pie con brazos arriba'),
  ('NFtolzVDlDw', '40 s x lado · suave',   null),
  ('fqbYZaqpBXE', '30 s x lado · suave',   'Liberación de pantorrilla en cuatro apoyos'),
  ('v3vGqCf8X6M', '30 s x lado · control', 'Equilibrio en un pie junto a la pared'),
  -- siguen por repeticiones, solo cambia el nombre (los de El Reino)
  ('8mD9DHn2eik', null, 'Sentadilla a una pierna con pie atrás'),
  ('tiEKyJ6siQ0', null, 'Desplante bajo con alcance al frente'),
  ('-rekvU_GAjg', null, 'Elevación de talones en un escalón'),
  ('ZYkxQK5BopY', null, 'Elevación de talón a una pierna con rodilla doblada'),
  ('g_FnSyWNl68', null, 'Media sentadilla en puntas de pie'),
  ('qbgmO-T5OWk', null, 'Tobillo de pie con rodilla adelante'),
  ('IjLoU9G5rzQ', null, 'Rodilla adelante a una pierna con apoyo'),
  ('qNQIL9Z-AK4', null, 'Rodilla adelante a una pierna sin apoyo')
)
update exercises e set reps_range = coalesce(n.reps, e.reps_range), name = coalesce(n.nombre, e.name)
from n where e.bloque = 2 and e.session_id in (select id from t_ses) and right(e.video_url, 11) = n.vid;

-- Cierre
update exercises e set reps_range = case when s.recup then '10 min · caminata suave' else '2 min · caminata suave' end
from t_ses s where s.id = e.session_id and e.bloque = 5 and e.name = 'Recuperación muscular';

insert into exercises (session_id, name, muscle_group, sets_count, reps_range, video_url, order_index, bloque)
select s.id, c.name, c.grupo, 1, c.reps, 'https://youtube.com/shorts/' || c.vid, c.ord, 5
from t_ses s join (values
  (false, 'Estiramiento de flexor de cadera de pie', 'Cierre · cadera',  '30 s x lado · suave', 'EOfF_x1i68Y', 100),
  (false, 'Figura 4 y rodillas al pecho',            'Cierre · glúteos', '30 s x lado · suave', 'EAtHqyhe44A', 101),
  (false, 'Giro de columna acostado',                'Cierre · espalda', '30 s x lado · suave', '-XUiffVYMZA', 102),
  (false, 'Respiración diafragmática',               'Cierre · calma',   '1 min · suave',       'V6zBS_ENSa4', 103),
  (true,  'Respiración diafragmática',               'Cierre · calma',   '2 min · suave',       'V6zBS_ENSa4', 103)
) c(recup, name, grupo, reps, vid, ord) on c.recup = s.recup;

commit;
-- Después: correr auditoria_clientas.sql (todo en 0).
