-- CineBox: execute uma única vez no Supabase > SQL Editor > New query.
-- Cria o campo de vídeo para filmes e o bucket público para os arquivos.
-- Upload, edição e exclusão são permitidos somente ao administrador cadastrado.

alter table public.titles
  add column if not exists video_url text not null default '';

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'cinebox-videos',
  'cinebox-videos',
  true,
  52428800,
  array['video/mp4','video/webm','video/ogg','video/quicktime']
)
on conflict (id) do update set
  public = true,
  file_size_limit = 52428800,
  allowed_mime_types = array['video/mp4','video/webm','video/ogg','video/quicktime'];

-- Qualquer visitante pode assistir/baixar os arquivos públicos do catálogo.
drop policy if exists "CineBox videos public read" on storage.objects;
create policy "CineBox videos public read"
on storage.objects for select
to anon, authenticated
using (bucket_id = 'cinebox-videos');

-- Somente a conta administradora pode enviar novos arquivos.
drop policy if exists "CineBox videos admin insert" on storage.objects;
create policy "CineBox videos admin insert"
on storage.objects for insert
to authenticated
with check (bucket_id = 'cinebox-videos' and public.is_cinebox_admin());

-- Somente a conta administradora pode substituir ou alterar arquivos.
drop policy if exists "CineBox videos admin update" on storage.objects;
create policy "CineBox videos admin update"
on storage.objects for update
to authenticated
using (bucket_id = 'cinebox-videos' and public.is_cinebox_admin())
with check (bucket_id = 'cinebox-videos' and public.is_cinebox_admin());

-- Somente a conta administradora pode excluir arquivos.
drop policy if exists "CineBox videos admin delete" on storage.objects;
create policy "CineBox videos admin delete"
on storage.objects for delete
to authenticated
using (bucket_id = 'cinebox-videos' and public.is_cinebox_admin());
