-- Escalera de progresión por ejercicio (reglas en escalera.js). Solo agrega, no cambia datos existentes.
-- escalon: versión×10 + escalón (0 a 5; 6 = llegó al tope), −1 = ese día no cuenta, null = fila de antes de la escalera.
alter table public.carga_log add column if not exists escalon smallint;
alter table public.carga_log add column if not exists nivel smallint;
-- Hasta dónde le alcanza el peso en casa: "No tengo más peso" y con qué lo reemplaza
create table if not exists public.carga_limites(
  client_id uuid not null references public.profiles(id) on delete cascade,
  clave text not null,
  alterno text check (alterno in ('mochila','botellas','nada')),
  desde date not null default current_date,
  primary key (client_id, clave)
);
alter table public.carga_limites enable row level security;
create policy "Limites: propios o admin" on public.carga_limites for all to authenticated
  using (client_id = auth.uid() or is_admin()) with check (client_id = auth.uid() or is_admin());
grant select, insert, update, delete on public.carga_limites to authenticated;
