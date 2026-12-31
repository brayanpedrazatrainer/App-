-- Primera tanda de videos de Brayan (9), aprobada el 2026-12-30. Respaldo de lo que cambia: tabla respaldo_videos_20261230.
-- Compuestos: exercises.compuesto dice cuál reemplaza ese cardio cuando la clienta ya domina sus partes (regla en escalera.js).
alter table exercises add column if not exists compuesto text;

create table if not exists respaldo_videos_20261230 as
  select * from exercises where id in (
    '7f9c6cb7-35eb-415f-ad80-aff58c73c826','ae0e3927-d8e2-4e91-85f7-8e6fb02157ec','a0acc80d-4add-4a03-bc79-2a245c73140d',
    'bb756dce-6ec4-499d-beae-26adc1b96f2f','e6b11588-4446-4d8a-947d-7a65582e4b4d','b650444c-8f49-487a-abca-2215c3cf9a95',
    '4b8e3464-b767-4bbe-9149-2efffe248edc','d3dad7d7-94d4-439f-83b2-68f0dc9f1f09','a24a6089-047b-4d8b-9cd8-b72c0bab303f',
    'ec284a6e-9862-4696-8dab-3130ec2c4901','3d8f1aab-56cb-46dd-bb34-cc3fe87263a7','2ee22e11-3192-4f55-99a0-530cb2227a4c');
alter table respaldo_videos_20261230 enable row level security;

insert into variantes(familia,escenario,nombre,video_url,descripcion) values
 ('sentadilla_hombros','B','Sentadilla con mancuernas en hombros','https://youtube.com/shorts/yKARR4beaXY',null),
 ('desplante_elevado','A','Desplantes con pierna elevada','https://youtube.com/shorts/nvCsChPgzSw','Igual que en el video, pero sin mancuernas. Apoya el pie de adelante en un escalón firme.'),
 ('desplante_elevado','B','Desplantes con pierna elevada y mancuernas','https://youtube.com/shorts/nvCsChPgzSw','Apoya el pie de adelante en un escalón firme.'),
 ('sentadilla_sumo','A','Sentadilla sumo','https://youtube.com/shorts/KGjrW7SIQEU','Igual que en el video, pero sin mancuernas.'),
 ('sentadilla_sumo','B','Sentadilla sumo con mancuernas','https://youtube.com/shorts/KGjrW7SIQEU',null),
 ('sentadilla_lateral','A','Sentadilla lateral','https://youtube.com/shorts/-aOUJA9yDo8','Igual que en el video, pero sin mancuernas.'),
 ('sentadilla_lateral','B','Sentadilla lateral con mancuernas','https://youtube.com/shorts/-aOUJA9yDo8',null),
 ('sentadilla_pierna_lateral','A','Sentadilla y pierna arriba lateral','https://youtube.com/shorts/accTvcrE4qE','Igual que en el video, pero sin mancuernas.'),
 ('sentadilla_pierna_lateral','B','Sentadilla y pierna arriba lateral con mancuernas','https://youtube.com/shorts/accTvcrE4qE',null),
 ('sentadilla_salto','L','Sentadilla con levantamiento de talón','https://youtube.com/shorts/uIPtf8a1wdc',null),
 ('sentadilla_press','B','Sentadilla y press militar','https://youtu.be/I3hf03Zldyw','Con mancuernas más livianas que las de tu press de hombro.'),
 ('sentadilla_swing','B','Sentadilla y swing','https://youtube.com/shorts/nhvcYWCFzG4','Con mancuernas livianas, sube las pesas con la fuerza de la cadera.')
on conflict (familia,escenario) do update set nombre=excluded.nombre,video_url=excluded.video_url,descripcion=excluded.descripcion;
update variantes set video_url='https://youtu.be/2JGh0yCxAtw',descripcion='Lleva la cadera atrás con los brazos al frente.' where familia='peso_muerto_rumano' and escenario='A';

-- Cardio: sentadilla con salto en tren superior (creciente y semana 2)
update exercises set name='Sentadilla con salto',familia='sentadilla_salto',impacto='alto',video_url='https://youtube.com/shorts/QQfBI3x_tsk'
 where id in ('7f9c6cb7-35eb-415f-ad80-aff58c73c826','ae0e3927-d8e2-4e91-85f7-8e6fb02157ec');
-- Fuerza de lado (segunda sesión de pierna de creciente y semana 2)
update exercises set name='Sentadilla lateral',familia='sentadilla_lateral',video_url='https://youtube.com/shorts/-aOUJA9yDo8'
 where id in ('a0acc80d-4add-4a03-bc79-2a245c73140d','bb756dce-6ec4-499d-beae-26adc1b96f2f');
-- Sentadilla sumo en cuerpo completo de las semanas 2 y 4
update exercises set name='Sentadilla sumo con mancuernas',familia='sentadilla_sumo',video_url='https://youtube.com/shorts/KGjrW7SIQEU'
 where id in ('4b8e3464-b767-4bbe-9149-2efffe248edc','d3dad7d7-94d4-439f-83b2-68f0dc9f1f09');
-- Estabilidad: semana 4, y en la Integradora A (la zancada pasa al archivo con su historial)
update exercises set name='Sentadilla y pierna arriba lateral',familia='sentadilla_pierna_lateral',reps_range='10 x lado · Peso corporal / RPE 5 · 60s desc',video_url='https://youtube.com/shorts/accTvcrE4qE'
 where id='e6b11588-4446-4d8a-947d-7a65582e4b4d';
insert into exercises(session_id,name,muscle_group,sets_count,reps_range,video_url,order_index,patron,bloque,familia,equipo)
 select session_id,'Sentadilla y pierna arriba lateral',muscle_group,sets_count,reps_range,'https://youtube.com/shorts/accTvcrE4qE',order_index,patron,bloque,'sentadilla_pierna_lateral','cuerpo'
 from exercises where id='b650444c-8f49-487a-abca-2215c3cf9a95' and session_id='c73fea92-5c94-4610-a5a1-86da3fd247f8';
update exercises set session_id='5fee574e-b7eb-433b-8481-49ee84c48903' where id='b650444c-8f49-487a-abca-2215c3cf9a95';
-- Compuestos en cuerpo completo: press (creciente 1 y semana 2), swing (creciente 2 y semana 3)
update exercises set compuesto='sentadilla_press' where id in ('a24a6089-047b-4d8b-9cd8-b72c0bab303f','3d8f1aab-56cb-46dd-bb34-cc3fe87263a7');
update exercises set compuesto='sentadilla_swing' where id in ('ec284a6e-9862-4696-8dab-3130ec2c4901','2ee22e11-3192-4f55-99a0-530cb2227a4c');
