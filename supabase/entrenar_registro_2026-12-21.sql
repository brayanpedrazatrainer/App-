-- Pestaña "Entrenar" del admin (2026-12-21): Brayan registra series, kg, repeticiones y tiempo mientras entrena.
-- Tablas nuevas, solo admin. Lo que marca también queda en las tablas que ya usa la app de la clienta
-- (exercise_completions = series marcadas, carga_log = peso y esfuerzo, scheduled_sessions = completada).

create table if not exists public.entreno_registros (
  id bigint generated always as identity primary key,
  client_id uuid not null references public.profiles(id) on delete cascade,
  fecha date not null,
  clave text not null,                    -- id del ejercicio, o 'extra:nombre' si Brayan lo agregó en la sesión
  exercise_id uuid references public.exercises(id) on delete set null,
  session_id uuid references public.sessions(id) on delete set null,
  nombre text not null,
  patron text,                            -- uno de los 7 patrones, o null (calentamiento, blindaje, cardio…)
  bloque smallint,
  serie smallint not null check (serie between 0 and 30),
  hecha boolean not null default true,
  kg numeric check (kg is null or kg between 0 and 500),
  reps smallint check (reps is null or reps between 0 and 500),
  segundos integer check (segundos is null or segundos between 0 and 7200),
  esfuerzo smallint check (esfuerzo is null or esfuerzo between 1 and 3),
  fase text,
  escenario text,
  creado timestamptz not null default now(),
  unique (client_id, fecha, clave, serie)
);
create index if not exists entreno_registros_cliente_fecha on public.entreno_registros (client_id, fecha desc);
create index if not exists entreno_registros_ejercicio on public.entreno_registros (exercise_id);
create index if not exists entreno_registros_sesion on public.entreno_registros (session_id);

create table if not exists public.entreno_sesiones (
  client_id uuid not null references public.profiles(id) on delete cascade,
  fecha date not null,
  semaforo text check (semaforo is null or semaforo in ('verde','amarillo','rojo')),
  escenario text check (escenario is null or escenario in ('A','B','C')),
  minutos integer check (minutos is null or minutos between 0 and 600),
  nota text check (nota is null or length(nota) <= 2000),
  actualizado timestamptz not null default now(),
  primary key (client_id, fecha)
);

alter table public.entreno_registros enable row level security;
alter table public.entreno_sesiones enable row level security;
revoke all on public.entreno_registros, public.entreno_sesiones from anon;
grant select, insert, update, delete on public.entreno_registros, public.entreno_sesiones to authenticated;

drop policy if exists "Solo admin" on public.entreno_registros;
create policy "Solo admin" on public.entreno_registros for all to authenticated
  using ((select public.is_admin())) with check ((select public.is_admin()));
drop policy if exists "Solo admin" on public.entreno_sesiones;
create policy "Solo admin" on public.entreno_sesiones for all to authenticated
  using ((select public.is_admin())) with check ((select public.is_admin()));

-- El admin puede leer (no cambiar) el check-in del día
drop policy if exists "Admin lee checkins" on public.checkins;
create policy "Admin lee checkins" on public.checkins for select to authenticated using ((select public.is_admin()));

-- Una serie: la guarda o la desmarca, y la refleja en exercise_completions
create or replace function public.entreno_serie(p jsonb) returns void
language plpgsql security definer set search_path to 'public' as $$
declare
  v_c uuid := (p->>'client_id')::uuid; v_f date := (p->>'fecha')::date;
  v_e uuid := nullif(p->>'exercise_id','')::uuid; v_s smallint := (p->>'serie')::smallint;
begin
  if not is_admin() then raise exception 'Sin permiso'; end if;
  if coalesce((p->>'hecha')::boolean, true) then
    insert into entreno_registros (client_id, fecha, clave, exercise_id, session_id, nombre, patron, bloque, serie, kg, reps, segundos, fase, escenario)
    values (v_c, v_f, p->>'clave', v_e, nullif(p->>'session_id','')::uuid, p->>'nombre', p->>'patron', (p->>'bloque')::smallint, v_s,
            (p->>'kg')::numeric, (p->>'reps')::smallint, (p->>'segundos')::integer, p->>'fase', p->>'escenario')
    on conflict (client_id, fecha, clave, serie) do update
      set kg = excluded.kg, reps = excluded.reps, segundos = excluded.segundos, nombre = excluded.nombre,
          patron = excluded.patron, escenario = excluded.escenario, fase = excluded.fase, session_id = excluded.session_id;
    if v_e is not null then
      insert into exercise_completions (client_id, exercise_id, set_number, completed_on)
      values (v_c, v_e, v_s, v_f) on conflict (client_id, exercise_id, set_number, completed_on) do nothing;
    end if;
  else
    delete from entreno_registros where client_id = v_c and fecha = v_f and clave = p->>'clave' and serie = v_s;
    if v_e is not null then
      delete from exercise_completions where client_id = v_c and exercise_id = v_e and set_number = v_s and completed_on = v_f;
    end if;
  end if;
end $$;

-- Cómo se sintió (1 sobrada, 2 justa, 3 al límite): la app usa carga_log para sugerir el peso en la misma fase del siguiente ciclo
create or replace function public.entreno_esfuerzo(p jsonb) returns void
language plpgsql security definer set search_path to 'public' as $$
declare
  v_c uuid := (p->>'client_id')::uuid; v_f date := (p->>'fecha')::date;
  v_e uuid := nullif(p->>'exercise_id','')::uuid; v_ef smallint := (p->>'esfuerzo')::smallint; v_kg numeric;
begin
  if not is_admin() then raise exception 'Sin permiso'; end if;
  update entreno_registros set esfuerzo = v_ef where client_id = v_c and fecha = v_f and clave = p->>'clave';
  if v_e is not null and p->>'fase' is not null then
    select max(kg) into v_kg from entreno_registros where client_id = v_c and fecha = v_f and clave = p->>'clave';
    insert into carga_log (client_id, exercise_id, patron, escenario, fase, fecha, kg, esfuerzo)
    select v_c, v_e, e.patron, p->>'escenario', p->>'fase', v_f, v_kg, v_ef from exercises e where e.id = v_e
    on conflict (client_id, exercise_id, fecha, fase) do update set kg = excluded.kg, esfuerzo = excluded.esfuerzo, escenario = excluded.escenario;
  end if;
end $$;

-- Datos del día (cómo llegó, dónde entrena, nota, minutos). Con 'completada' cambia el estado de la sesión del calendario
create or replace function public.entreno_dia(p jsonb) returns void
language plpgsql security definer set search_path to 'public' as $$
declare v_c uuid := (p->>'client_id')::uuid; v_f date := (p->>'fecha')::date;
begin
  if not is_admin() then raise exception 'Sin permiso'; end if;
  insert into entreno_sesiones (client_id, fecha, semaforo, escenario, minutos, nota)
  values (v_c, v_f, p->>'semaforo', p->>'escenario', (p->>'minutos')::integer, nullif(p->>'nota',''))
  on conflict (client_id, fecha) do update set semaforo = excluded.semaforo, escenario = excluded.escenario,
    minutos = excluded.minutos, nota = excluded.nota, actualizado = now();
  if p ? 'completada' then
    update scheduled_sessions set status = case when (p->>'completada')::boolean then 'completed' else 'pending' end
     where client_id = v_c and scheduled_date = v_f;
  end if;
end $$;

revoke all on function public.entreno_serie(jsonb), public.entreno_esfuerzo(jsonb), public.entreno_dia(jsonb) from public, anon;
grant execute on function public.entreno_serie(jsonb), public.entreno_esfuerzo(jsonb), public.entreno_dia(jsonb) to authenticated;
