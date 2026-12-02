-- RYK Property Hub database setup (run in Supabase SQL Editor)
create table if not exists public.properties (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  type text not null,
  price numeric not null check (price > 0),
  area text not null,
  details text default '',
  seller_phone text default '',
  image_url text default '',
  status text not null default 'draft' check (status in ('active','sold','draft')),
  created_at timestamptz not null default now()
);
alter table public.properties enable row level security;
grant select on public.properties to anon;
grant select, insert, update, delete on public.properties to authenticated;
drop policy if exists "Anyone can view active listings" on public.properties;
create policy "Anyone can view active listings" on public.properties for select using (status = 'active');
-- Replace YOUR_ADMIN_EMAIL with the exact email used for your Supabase admin account.
drop policy if exists "Admin manages properties" on public.properties;
create policy "Admin manages properties" on public.properties for all to authenticated
using ((auth.jwt()->>'email') = 'YOUR_ADMIN_EMAIL')
with check ((auth.jwt()->>'email') = 'YOUR_ADMIN_EMAIL');

insert into storage.buckets (id, name, public) values ('property-images','property-images',true)
on conflict (id) do update set public = true;
drop policy if exists "Public can view property photos" on storage.objects;
create policy "Public can view property photos" on storage.objects for select using (bucket_id = 'property-images');
drop policy if exists "Admin uploads property photos" on storage.objects;
create policy "Admin uploads property photos" on storage.objects for insert to authenticated
with check (bucket_id = 'property-images' and (auth.jwt()->>'email') = 'YOUR_ADMIN_EMAIL');
drop policy if exists "Admin updates property photos" on storage.objects;
create policy "Admin updates property photos" on storage.objects for update to authenticated
using (bucket_id = 'property-images' and (auth.jwt()->>'email') = 'YOUR_ADMIN_EMAIL')
with check (bucket_id = 'property-images' and (auth.jwt()->>'email') = 'YOUR_ADMIN_EMAIL');
drop policy if exists "Admin deletes property photos" on storage.objects;
create policy "Admin deletes property photos" on storage.objects for delete to authenticated
using (bucket_id = 'property-images' and (auth.jwt()->>'email') = 'YOUR_ADMIN_EMAIL');
