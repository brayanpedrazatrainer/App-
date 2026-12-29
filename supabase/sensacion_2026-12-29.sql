-- ¿Cómo te sentiste en el entreno de hoy? 1 = Sobrada, 2 = Justa, 3 = Al límite. La marca la clienta al cerrar su sesión.
alter table public.scheduled_sessions add column if not exists sensacion smallint check (sensacion between 1 and 3);
