-- Brayan sube fotos de antes/después desde el admin a la carpeta de cualquier clienta (2026-11-30).
-- Antes solo la clienta podía subir a su carpeta; el admin solo podía verlas.
drop policy if exists "Fotos: subir a su carpeta" on storage.objects;
create policy "Fotos: subir a su carpeta" on storage.objects for insert to authenticated
  with check (bucket_id = 'fotos' and ((storage.foldername(name))[1] = auth.uid()::text or public.is_admin()));

drop policy if exists "Fotos: reemplazar en su carpeta" on storage.objects;
create policy "Fotos: reemplazar en su carpeta" on storage.objects for update to authenticated
  using (bucket_id = 'fotos' and ((storage.foldername(name))[1] = auth.uid()::text or public.is_admin()))
  with check (bucket_id = 'fotos' and ((storage.foldername(name))[1] = auth.uid()::text or public.is_admin()));
