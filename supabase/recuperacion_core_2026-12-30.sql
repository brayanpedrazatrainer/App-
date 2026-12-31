-- Recuperación Activa con core y más movilidad, aprobado por Brayan el 2026-12-30. Solo agrega: ningún ejercicio sale.
-- El core va en el bloque 3 (con semáforo rojo no aparece). sets_count 2 = principiante; la app suma 1 ronda por nivel.
-- Puente de glúteo va sin familia para que no cambie a hip thrust con peso en gimnasio.
do $$
declare v3 uuid; v7 uuid;
begin
  if exists (select 1 from exercises e join plantilla_tarjetas t on t.session_id=e.session_id where t.tipo='recuperacion_activa' and e.bloque=3) then
    raise exception 'El core ya estaba agregado';
  end if;
  -- Menguante A compartía sesiones con luna llena y luna nueva: ahora tiene las suyas
  insert into sessions(program_id,week_number,day_number,session_type)
    select program_id,3,5,session_type from sessions where id='dd36552c-a453-421e-9fc7-0cbd1651f6d3' returning id into v3;
  insert into sessions(program_id,week_number,day_number,session_type)
    select program_id,3,6,session_type from sessions where id='dc41632a-4daa-4e2b-9cec-a35729b20579' returning id into v7;
  insert into exercises(session_id,name,muscle_group,sets_count,reps_range,video_url,order_index,patron,bloque,carga_pct,carga_kg,tempo,cue,familia,equipo,impacto,compuesto)
    select case when session_id='dd36552c-a453-421e-9fc7-0cbd1651f6d3' then v3 else v7 end,name,muscle_group,sets_count,reps_range,video_url,order_index,patron,bloque,carga_pct,carga_kg,tempo,cue,familia,equipo,impacto,compuesto
    from exercises where session_id in ('dd36552c-a453-421e-9fc7-0cbd1651f6d3','dc41632a-4daa-4e2b-9cec-a35729b20579');
  update plantilla_tarjetas set session_id=v3 where tipo='recuperacion_activa' and fase='menguante_a' and orden=3;
  update plantilla_tarjetas set session_id=v7 where tipo='recuperacion_activa' and fase='menguante_a' and orden=7;
  -- Días futuros ya generados por el motor que caen en menguante A (los puestos a mano no se tocan)
  update scheduled_sessions s set session_id=case when s.session_id='dd36552c-a453-421e-9fc7-0cbd1651f6d3' then v3 else v7 end
    from profiles p where p.id=s.client_id and p.ruta='lunar' and p.ancla is not null and s.origen='motor' and s.status='pending' and s.ajuste is null
      and s.scheduled_date>'2026-12-30' and s.session_id in ('dd36552c-a453-421e-9fc7-0cbd1651f6d3','dc41632a-4daa-4e2b-9cec-a35729b20579')
      and ((s.scheduled_date-p.ancla) % coalesce(p.duracion_ciclo,28))+1 between coalesce(p.duracion_ciclo,28)-11 and coalesce(p.duracion_ciclo,28)-5;

  insert into exercises(session_id,name,muscle_group,sets_count,reps_range,video_url,order_index,bloque,equipo,familia)
  select g.sid,x.n,x.m,x.s,x.r,'https://youtube.com/shorts/'||x.v,x.o,x.b,x.eq,x.fam
  from (select distinct session_id sid, case when fase in ('semana_1','luna_nueva','menguante_b') then 'calma' when fase in ('semana_3','semana_4','menguante_a') then 'media' else 'fuerte' end g
        from plantilla_tarjetas where tipo='recuperacion_activa') g
  join (values
    ('calma','Rotación de tronco en 90/90','Movilidad · columna y cadera',1,'45 s x lado · suave','uCszPKmZr8Q',17,2,'cuerpo',null),
    ('calma','Limpiaparabrisas de cadera','Movilidad · cadera',1,'60 s · suave','sKVd-J1hwdU',18,2,'cuerpo',null),
    ('media','90/90 con brazos abiertos','Movilidad · cadera',1,'45 s x lado · suave','B6HmWp7O_Ac',17,2,'cuerpo',null),
    ('media','Giro de pie con brazos arriba','Movilidad · columna y costado',1,'45 s · suave','VM6iWR82RXw',18,2,'cuerpo',null),
    ('fuerte','Giro de pie con brazos arriba','Movilidad · columna y costado',1,'45 s · suave','VM6iWR82RXw',17,2,'cuerpo',null),
    ('fuerte','El mejor del mundo (zancada con rotación)','Movilidad · cadera y columna torácica',1,'30 s x lado · suave','ByWXnJy9l3s',18,2,'cuerpo',null),
    ('calma','Dead bug','Core profundo',2,'10 x lado · Peso corporal · 45s desc','anVITc_Rk-U',30,3,null,null),
    ('calma','Bird dog','Core · control motor',2,'10 x lado · Peso corporal · 45s desc','jUn83CWuZSA',31,3,null,null),
    ('calma','Puente de glúteo','Extensión cadera',2,'15 reps · Peso corporal · 45s desc','LdxuIIRc_EA',32,3,'cuerpo',null),
    ('media','Bird dog','Core · control motor',2,'10 x lado · Peso corporal · 45s desc','jUn83CWuZSA',30,3,null,null),
    ('media','Toque de talones en plancha','Anti-rotación core',2,'12 x lado · 45s desc','q-tE2_uG5Uk',31,3,'cuerpo',null),
    ('media','Pallof press con banda','Anti-rotación core',2,'12 x lado · Banda ligera · 45s desc','KFgtBsL_kkM',32,3,'banda','pallof'),
    ('fuerte','Toque de hombros en plancha','Anti-rotación core',2,'30 s · 45s desc','A5itzSzkRJo',30,3,'cuerpo',null),
    ('fuerte','Plancha lateral con rotación','Anti-rotación core',2,'12 x lado · 45s desc','w8_PMlazKhc',31,3,'cuerpo',null),
    ('fuerte','Bicicleta abdominal','Core · oblicuos',2,'30 s · 45s desc','i_xn9vmWJrI',32,3,'cuerpo',null)
  ) x(g,n,m,s,r,v,o,b,eq,fam) on x.g=g.g;
  update exercises set patron='extension_cadera' where bloque=3 and name='Puente de glúteo' and order_index=32 and familia is null
    and session_id in (select session_id from plantilla_tarjetas where tipo='recuperacion_activa');
end $$;
