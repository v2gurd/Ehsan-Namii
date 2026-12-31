-- Ehsan Nami portfolio schema
-- This migration has already been applied to project psvesfkxtmlnjyhphsfs.

create table if not exists public.en_gallery (
  id uuid primary key default gen_random_uuid(),
  title text not null default '',
  caption text not null default '',
  image_path text not null,
  alt_text text not null default '',
  category text not null default 'portfolio',
  sort_order integer not null default 0,
  is_published boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
alter table public.en_gallery enable row level security;
create policy "en_gallery_public_read" on public.en_gallery for select to anon, authenticated using (is_published = true or (auth.jwt() ->> 'email') = 'nami@ehsan-nami.com');
create policy "en_gallery_admin_insert" on public.en_gallery for insert to authenticated with check ((auth.jwt() ->> 'email') = 'nami@ehsan-nami.com');
create policy "en_gallery_admin_update" on public.en_gallery for update to authenticated using ((auth.jwt() ->> 'email') = 'nami@ehsan-nami.com') with check ((auth.jwt() ->> 'email') = 'nami@ehsan-nami.com');
create policy "en_gallery_admin_delete" on public.en_gallery for delete to authenticated using ((auth.jwt() ->> 'email') = 'nami@ehsan-nami.com');
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('ehsan-portfolio', 'ehsan-portfolio', true, 12582912, array['image/jpeg','image/png','image/webp','image/avif'])
on conflict (id) do update set public = true, file_size_limit = 12582912, allowed_mime_types = excluded.allowed_mime_types;
create policy "en_portfolio_public_read" on storage.objects for select to anon, authenticated using (bucket_id = 'ehsan-portfolio');
create policy "en_portfolio_admin_insert" on storage.objects for insert to authenticated with check (bucket_id = 'ehsan-portfolio' and (auth.jwt() ->> 'email') = 'nami@ehsan-nami.com');
create policy "en_portfolio_admin_update" on storage.objects for update to authenticated using (bucket_id = 'ehsan-portfolio' and (auth.jwt() ->> 'email') = 'nami@ehsan-nami.com') with check (bucket_id = 'ehsan-portfolio' and (auth.jwt() ->> 'email') = 'nami@ehsan-nami.com');
create policy "en_portfolio_admin_delete" on storage.objects for delete to authenticated using (bucket_id = 'ehsan-portfolio' and (auth.jwt() ->> 'email') = 'nami@ehsan-nami.com');
