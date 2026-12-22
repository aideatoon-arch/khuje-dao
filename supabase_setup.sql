-- =====================================================================
-- খুঁজে দাও | Lost & Found BD — Supabase Database & Storage Setup
-- =====================================================================
-- Supabase ড্যাশবোর্ডে গিয়ে: SQL Editor → New query → এই পুরো কোড পেস্ট করে Run করুন।
-- এটি শুধু একবার রান করলেই হবে।

-- ১. বিজ্ঞপ্তির টেবিল (public.reports)
create table if not exists public.reports (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  type text not null check (type in ('হারিয়েছে', 'পাওয়া গেছে')),
  title text not null check (char_length(trim(title)) between 1 and 80),
  category text not null check (category in ('মোবাইল', 'আইডি কার্ড', 'ব্যাগ', 'ডকুমেন্ট', 'অন্যান্য')),
  location text not null check (char_length(trim(location)) between 1 and 100),
  report_date date not null default current_date,
  poster_name text not null default 'কমিউনিটি সদস্য',
  phone text not null check (char_length(trim(phone)) between 7 and 20),
  description text default '',
  photo_url text default '',
  resolved boolean not null default false,
  created_at timestamptz not null default now()
);

-- দ্রুত লোড করার জন্য ইনডেক্স
create index if not exists reports_created_at_idx on public.reports (created_at desc);
create index if not exists reports_user_id_idx on public.reports (user_id);

-- ২. নিরাপত্তা (Row Level Security)
alter table public.reports enable row level security;

-- সবাই সব বিজ্ঞপ্তি দেখতে পারবে (যেকোনো ফোন থেকেই)
drop policy if exists "Public can read all reports" on public.reports;
create policy "Public can read all reports"
  on public.reports
  for select
  using (true);

-- শুধু লগইন করা ইউজার নিজের নামে বিজ্ঞপ্তি দিতে পারবে
drop policy if exists "Authenticated users can insert own reports" on public.reports;
create policy "Authenticated users can insert own reports"
  on public.reports
  for insert
  to authenticated
  with check (auth.uid() = user_id);

-- শুধু পোস্টের মালিক নিজের পোস্ট আপডেট (যেমন: উদ্ধার হয়েছে) করতে পারবে
drop policy if exists "Owners can update own reports" on public.reports;
create policy "Owners can update own reports"
  on public.reports
  for update
  to authenticated
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

-- শুধু পোস্টের মালিক নিজের পোস্ট মুছে ফেলতে পারবে
drop policy if exists "Owners can delete own reports" on public.reports;
create policy "Owners can delete own reports"
  on public.reports
  for delete
  to authenticated
  using (auth.uid() = user_id);

-- ৩. ছবির জন্য পাবলিক স্টোরেজ বাকেট (report-photos, সর্বোচ্চ ২ MB)
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'report-photos',
  'report-photos',
  true,
  2097152,
  array['image/jpeg', 'image/png', 'image/webp', 'image/gif']
)
on conflict (id) do update
  set public = excluded.public,
      file_size_limit = excluded.file_size_limit,
      allowed_mime_types = excluded.allowed_mime_types;

-- সবাই ছবি দেখতে পারবে
drop policy if exists "Public can view report photos" on storage.objects;
create policy "Public can view report photos"
  on storage.objects
  for select
  using (bucket_id = 'report-photos');

-- শুধু লগইন করা ইউজার নিজের user_id ফোল্ডারে ছবি আপলোড করতে পারবে
drop policy if exists "Authenticated users can upload own report photos" on storage.objects;
create policy "Authenticated users can upload own report photos"
  on storage.objects
  for insert
  to authenticated
  with check (
    bucket_id = 'report-photos'
    and (storage.foldername(name))[1] = auth.uid()::text
  );

-- শুধু ছবির মালিক নিজের ছবি মুছতে পারবে
drop policy if exists "Owners can delete own report photos" on storage.objects;
create policy "Owners can delete own report photos"
  on storage.objects
  for delete
  to authenticated
  using (
    bucket_id = 'report-photos'
    and (storage.foldername(name))[1] = auth.uid()::text
  );
