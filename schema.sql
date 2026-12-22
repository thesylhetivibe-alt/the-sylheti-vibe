-- Run this in Supabase SQL Editor. Public app is read-only; admin writes require authenticated users.
create extension if not exists pgcrypto;
create table if not exists public.admin_users (user_id uuid primary key references auth.users(id) on delete cascade, created_at timestamptz default now());

create table if not exists public.artists (
 id uuid primary key default gen_random_uuid(), name_bn text not null, name_en text not null,
 bio_bn text default '', bio_en text default '', image_url text default '', created_at timestamptz default now()
);
create table if not exists public.songs (
 id uuid primary key default gen_random_uuid(), artist_id uuid references public.artists(id) on delete set null,
 title_bn text not null, title_en text default '', singer text default '', lyricist text default '', composer text default '',
 audio_url text not null, cover_url text default '', album text default '', is_published boolean not null default false,
 created_at timestamptz default now()
);
create table if not exists public.radio_settings (
 id integer primary key default 1 check (id=1), stream_url text not null default '', title_bn text default 'লাইভ রেডিও', title_en text default 'Live Radio', updated_at timestamptz default now()
);
insert into public.radio_settings(id) values(1) on conflict do nothing;

alter table public.artists enable row level security;
alter table public.songs enable row level security;
alter table public.radio_settings enable row level security;
create policy "Public can read artists" on public.artists for select using (true);
create policy "Public can read published songs" on public.songs for select using (is_published = true);
create policy "Public can read radio settings" on public.radio_settings for select using (true);
create policy "Admins manage admin list" on public.admin_users for select to authenticated
 using (user_id = auth.uid());
create policy "Admins manage artists" on public.artists for all to authenticated
 using (exists (select 1 from public.admin_users a where a.user_id = auth.uid()))
 with check (exists (select 1 from public.admin_users a where a.user_id = auth.uid()));
create policy "Admins manage songs" on public.songs for all to authenticated
 using (exists (select 1 from public.admin_users a where a.user_id = auth.uid()))
 with check (exists (select 1 from public.admin_users a where a.user_id = auth.uid()));
create policy "Admins manage radio" on public.radio_settings for all to authenticated
 using (exists (select 1 from public.admin_users a where a.user_id = auth.uid()))
 with check (exists (select 1 from public.admin_users a where a.user_id = auth.uid()));

insert into storage.buckets(id,name,public) values ('music','music',true),('artist-images','artist-images',true) on conflict do nothing;
create policy "Public read music files" on storage.objects for select using (bucket_id in ('music','artist-images'));
create policy "Admins upload music files" on storage.objects for insert to authenticated
 with check (bucket_id in ('music','artist-images') and exists (select 1 from public.admin_users a where a.user_id = auth.uid()));
create policy "Admins update music files" on storage.objects for update to authenticated
 using (bucket_id in ('music','artist-images') and exists (select 1 from public.admin_users a where a.user_id = auth.uid()))
 with check (bucket_id in ('music','artist-images') and exists (select 1 from public.admin_users a where a.user_id = auth.uid()));
create policy "Admins delete music files" on storage.objects for delete to authenticated
 using (bucket_id in ('music','artist-images') and exists (select 1 from public.admin_users a where a.user_id = auth.uid()));
