-- Run this whole script in Supabase Dashboard > SQL Editor.
-- Create the admin user yourself in Authentication > Users (do NOT enable public sign-ups).
create table if not exists public.products (
  id uuid primary key,
  name text not null,
  description text not null default '',
  image_url text not null,
  created_at timestamptz not null default now()
);

alter table public.products enable row level security;

drop policy if exists "Public can view products" on public.products;
create policy "Public can view products"
on public.products for select
to anon, authenticated
using (true);

drop policy if exists "Authenticated admins can add products" on public.products;
create policy "Authenticated admins can add products"
on public.products for insert
to authenticated
with check (true);

drop policy if exists "Authenticated admins can update products" on public.products;
create policy "Authenticated admins can update products"
on public.products for update
to authenticated
using (true)
with check (true);

drop policy if exists "Authenticated admins can delete products" on public.products;
create policy "Authenticated admins can delete products"
on public.products for delete
to authenticated
using (true);

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('product-photos', 'product-photos', true, 8388608, array['image/jpeg','image/png','image/webp'])
on conflict (id) do update set public = true, file_size_limit = 8388608,
allowed_mime_types = array['image/jpeg','image/png','image/webp'];

drop policy if exists "Public can view product photos" on storage.objects;
create policy "Public can view product photos"
on storage.objects for select
to anon, authenticated
using (bucket_id = 'product-photos');

drop policy if exists "Authenticated admins can upload product photos" on storage.objects;
create policy "Authenticated admins can upload product photos"
on storage.objects for insert
to authenticated
with check (bucket_id = 'product-photos');

drop policy if exists "Authenticated admins can update product photos" on storage.objects;
create policy "Authenticated admins can update product photos"
on storage.objects for update
to authenticated
using (bucket_id = 'product-photos')
with check (bucket_id = 'product-photos');

drop policy if exists "Authenticated admins can delete product photos" on storage.objects;
create policy "Authenticated admins can delete product photos"
on storage.objects for delete
to authenticated
using (bucket_id = 'product-photos');
