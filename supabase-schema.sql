-- LEGACY.GARAGE database and security setup. Run in Supabase SQL Editor.
create table if not exists public.profiles (
 id uuid primary key references auth.users(id) on delete cascade,
 is_admin boolean not null default false
);
create table if not exists public.vehicles (
 id uuid primary key default gen_random_uuid(),
 vehicle_type text not null check(vehicle_type in ('Bike','Car')),
 title text not null, year integer not null, price numeric(12,2) not null default 0,
 kilometres integer, fuel text,
 status text not null default 'Available' check(status in ('Available','Sold')),
 description text, photo_url text, photo_urls text[] not null default '{}',
 created_at timestamptz not null default now()
);
alter table public.vehicles add column if not exists photo_urls text[] not null default '{}';
alter table public.vehicles enable row level security;
alter table public.profiles enable row level security;
create table if not exists public.enquiries (
 id uuid primary key default gen_random_uuid(),
 customer_name text not null,
 phone text not null,
 interest text not null,
 message text not null,
 status text not null default 'New' check(status in ('New','Contacted','Closed')),
 created_at timestamptz not null default now()
);
alter table public.enquiries enable row level security;
create or replace function public.is_legacy_admin()
returns boolean language sql stable security definer set search_path=public
as $$ select exists(select 1 from public.profiles where id=auth.uid() and is_admin=true); $$;
drop policy if exists "Public read available vehicles" on public.vehicles;
create policy "Public read available vehicles" on public.vehicles for select using(status='Available' or public.is_legacy_admin());
drop policy if exists "Admin insert vehicles" on public.vehicles;
create policy "Admin insert vehicles" on public.vehicles for insert with check(public.is_legacy_admin());
drop policy if exists "Admin update vehicles" on public.vehicles;
create policy "Admin update vehicles" on public.vehicles for update using(public.is_legacy_admin()) with check(public.is_legacy_admin());
drop policy if exists "Admin delete vehicles" on public.vehicles;
create policy "Admin delete vehicles" on public.vehicles for delete using(public.is_legacy_admin());
drop policy if exists "Owner reads own profile" on public.profiles;
create policy "Owner reads own profile" on public.profiles for select using(id=auth.uid());
drop policy if exists "Public can submit enquiries" on public.enquiries;
create policy "Public can submit enquiries" on public.enquiries for insert with check(
 length(trim(customer_name)) between 1 and 100 and length(trim(phone)) between 5 and 30
 and length(trim(message)) between 1 and 2000
);
drop policy if exists "Admins can read enquiries" on public.enquiries;
create policy "Admins can read enquiries" on public.enquiries for select using(public.is_legacy_admin());
drop policy if exists "Admins can update enquiries" on public.enquiries;
create policy "Admins can update enquiries" on public.enquiries for update using(public.is_legacy_admin()) with check(public.is_legacy_admin());
drop policy if exists "Admins can delete enquiries" on public.enquiries;
create policy "Admins can delete enquiries" on public.enquiries for delete using(public.is_legacy_admin());
insert into storage.buckets(id,name,public) values('vehicle-photos','vehicle-photos',true) on conflict(id) do update set public=true;
drop policy if exists "Public view vehicle photos" on storage.objects;
create policy "Public view vehicle photos" on storage.objects for select using(bucket_id='vehicle-photos');
drop policy if exists "Admin upload vehicle photos" on storage.objects;
create policy "Admin upload vehicle photos" on storage.objects for insert with check(bucket_id='vehicle-photos' and public.is_legacy_admin());
drop policy if exists "Admin delete vehicle photos" on storage.objects;
create policy "Admin delete vehicle photos" on storage.objects for delete using(bucket_id='vehicle-photos' and public.is_legacy_admin());

-- OWNER ACCOUNT SETUP:
-- 1) Supabase Dashboard > Authentication > Users > Add user.
-- 2) Create the owner's email and a strong password. This email is used as the username.
-- 3) Copy the new user's UUID and run:
-- insert into public.profiles(id,is_admin) values('PASTE-OWNER-USER-UUID-HERE',true);
-- 4) Disable public sign-ups in Authentication settings after creating the owner account.
