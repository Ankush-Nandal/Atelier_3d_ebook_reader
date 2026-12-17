-- Atelier shared library schema and security policies
-- Run in Supabase SQL Editor. Safe to re-run for the core objects/policies.
create extension if not exists pgcrypto;

create table if not exists public.user_roles (
  user_id uuid primary key references auth.users(id) on delete cascade,
  role text not null check (role in ('admin'))
);

create or replace function public.is_admin()
returns boolean language sql stable security definer set search_path = public
as $$ select exists (select 1 from public.user_roles where user_id = auth.uid() and role = 'admin'); $$;
revoke all on function public.is_admin() from public;
grant execute on function public.is_admin() to anon, authenticated;

create table if not exists public.books (
  id uuid primary key default gen_random_uuid(),
  title text not null, author text, description text, category text,
  file_path text not null, cover_path text, published boolean not null default false,
  created_by uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now()
);
-- Add any columns missing from an earlier Atelier setup without deleting existing rows.
alter table public.books add column if not exists author text;
alter table public.books add column if not exists description text;
alter table public.books add column if not exists category text;
alter table public.books add column if not exists file_path text;
alter table public.books add column if not exists cover_path text;
alter table public.books add column if not exists published boolean not null default false;
alter table public.books add column if not exists created_by uuid references auth.users(id) on delete set null;
alter table public.books add column if not exists created_at timestamptz not null default now();
alter table public.books enable row level security;
alter table public.user_roles enable row level security;

drop policy if exists "Anyone can read published Atelier books" on public.books;
create policy "Anyone can read published Atelier books" on public.books for select using (published = true or public.is_admin());
drop policy if exists "Admins can insert Atelier books" on public.books;
create policy "Admins can insert Atelier books" on public.books for insert to authenticated with check (public.is_admin());
drop policy if exists "Admins can update Atelier books" on public.books;
create policy "Admins can update Atelier books" on public.books for update to authenticated using (public.is_admin()) with check (public.is_admin());
drop policy if exists "Admins can delete Atelier books" on public.books;
create policy "Admins can delete Atelier books" on public.books for delete to authenticated using (public.is_admin());
drop policy if exists "Users can read own role" on public.user_roles;
create policy "Users can read own role" on public.user_roles for select to authenticated using (user_id = auth.uid() or public.is_admin());

grant select on public.books to anon, authenticated;
grant insert, update, delete on public.books to authenticated;
grant select on public.user_roles to authenticated;

insert into storage.buckets (id,name,public,file_size_limit,allowed_mime_types)
values ('books','books',true,52428800,array['application/pdf','image/jpeg'])
on conflict (id) do update set public = true, file_size_limit = 52428800, allowed_mime_types = array['application/pdf','image/jpeg'];

drop policy if exists "Public can read Atelier book files" on storage.objects;
create policy "Public can read Atelier book files" on storage.objects for select using (bucket_id = 'books');
drop policy if exists "Admins can upload Atelier book files" on storage.objects;
create policy "Admins can upload Atelier book files" on storage.objects for insert to authenticated with check (bucket_id = 'books' and public.is_admin());
drop policy if exists "Admins can update Atelier book files" on storage.objects;
create policy "Admins can update Atelier book files" on storage.objects for update to authenticated using (bucket_id = 'books' and public.is_admin()) with check (bucket_id = 'books' and public.is_admin());
drop policy if exists "Admins can delete Atelier book files" on storage.objects;
create policy "Admins can delete Atelier book files" on storage.objects for delete to authenticated using (bucket_id = 'books' and public.is_admin());
