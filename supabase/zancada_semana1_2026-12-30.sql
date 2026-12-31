-- Zancada estática como quinto ejercicio de pierna de la semana 1, sin quitar ninguno (aprobado por Brayan el 2026-12-30)
insert into exercises(session_id,name,muscle_group,sets_count,reps_range,video_url,order_index,patron,bloque,familia,equipo)
select '889104d7-58ab-4deb-b52f-cacb11afabf1','Zancada estática',muscle_group,2,reps_range,video_url,15,patron,3,'zancada',equipo
from exercises where id='b650444c-8f49-487a-abca-2215c3cf9a95'
and not exists(select 1 from exercises where session_id='889104d7-58ab-4deb-b52f-cacb11afabf1' and familia='zancada');
