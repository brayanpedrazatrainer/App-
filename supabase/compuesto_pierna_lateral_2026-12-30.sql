-- Corrección de Brayan del 2026-12-30: "Sentadilla y pierna arriba lateral" es compuesto y ningún ejercicio se queda sin lugar.
-- Vuelve la zancada estática a la Integradora A, con su historial
update exercises set session_id='c73fea92-5c94-4610-a5a1-86da3fd247f8' where id='b650444c-8f49-487a-abca-2215c3cf9a95';
delete from exercises e where e.id='559f2e3d-2784-4216-8158-253c9fef2951'
 and not exists(select 1 from carga_log c where c.exercise_id=e.id) and not exists(select 1 from exercise_completions c where c.exercise_id=e.id) and not exists(select 1 from entreno_registros c where c.exercise_id=e.id);
-- Vuelve la sentadilla con levantamiento de talón a la semana 4
update exercises e set name=r.name,familia=r.familia,reps_range=r.reps_range,video_url=r.video_url from respaldo_videos_20261230 r where r.id=e.id and e.id='e6b11588-4446-4d8a-947d-7a65582e4b4d';
-- Compuesto en tren superior: Integradora B (Luna Llena e inicio de Menguante) y semana 3
update exercises set compuesto='sentadilla_pierna_lateral' where id in ('03ab3720-6695-48a6-8874-e27dad8477bf','dad71ea2-0ad4-4248-8a2f-f5043b493692');
update variantes set descripcion='Igual que en el video, pero sin mancuernas. Cambia de pierna en cada ronda.' where familia='sentadilla_pierna_lateral' and escenario='A';
update variantes set descripcion='Con mancuernas livianas, cambia de pierna en cada ronda.' where familia='sentadilla_pierna_lateral' and escenario='B';
