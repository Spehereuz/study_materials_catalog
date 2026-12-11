-- Supabase Storage для «Каталогу навчальних матеріалів» (ЛР6).
-- Виконати один раз у Supabase Dashboard → SQL Editor → New query → Run.

-- Bucket публічний: файл відкривається за посиланням без автентифікації.
-- Розмір (до 25 МБ) і типи файлів (FR-19, FR-06) перевіряє сам Storage.
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'study-materials',
  'study-materials',
  true,
  26214400,
  array[
    'application/pdf',
    'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
    'application/vnd.openxmlformats-officedocument.presentationml.presentation',
    'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
    'text/plain',
    'image/png',
    'image/jpeg',
    'application/zip'
  ]
)
on conflict (id) do update set
  public = excluded.public,
  file_size_limit = excluded.file_size_limit,
  allowed_mime_types = excluded.allowed_mime_types;

-- Застосунок автентифікує користувачів через Firebase Auth, тому до
-- Supabase запити надходять з роллю anon. Політики дозволяють працювати
-- лише з файлами в папці users/ цього bucket:
--   users/{userId}/materials/{materialId}/{fileId}.{ext} — файли матеріалів;
--   users/{userId}/avatar.{jpg|png} — фото профілю.
drop policy if exists "study-materials: read" on storage.objects;
drop policy if exists "study-materials: upload" on storage.objects;
drop policy if exists "study-materials: update" on storage.objects;
drop policy if exists "study-materials: delete" on storage.objects;

create policy "study-materials: read"
  on storage.objects for select
  to anon, authenticated
  using (
    bucket_id = 'study-materials'
    and (storage.foldername(name))[1] = 'users'
  );

create policy "study-materials: upload"
  on storage.objects for insert
  to anon, authenticated
  with check (
    bucket_id = 'study-materials'
    and (storage.foldername(name))[1] = 'users'
  );

-- Потрібна для заміни фото профілю (upsert).
create policy "study-materials: update"
  on storage.objects for update
  to anon, authenticated
  using (
    bucket_id = 'study-materials'
    and (storage.foldername(name))[1] = 'users'
  )
  with check (
    bucket_id = 'study-materials'
    and (storage.foldername(name))[1] = 'users'
  );

create policy "study-materials: delete"
  on storage.objects for delete
  to anon, authenticated
  using (
    bucket_id = 'study-materials'
    and (storage.foldername(name))[1] = 'users'
  );
