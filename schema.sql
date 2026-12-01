-- Chạy toàn bộ nội dung này trong Supabase SQL Editor.
-- Tạo profile tự động; người dùng mới mặc định là user, không thể tự nâng quyền.
create table if not exists public.profiles (
 id uuid primary key references auth.users(id) on delete cascade,
 email text,
 role text not null default 'user' check (role in ('user','admin')),
 created_at timestamptz not null default now()
);
create or replace function public.handle_new_user()
returns trigger language plpgsql security definer set search_path = public as $$
begin
 insert into public.profiles(id,email) values(new.id,new.email)
 on conflict (id) do update set email=excluded.email;
 return new;
end; $$;
drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created after insert on auth.users
 for each row execute procedure public.handle_new_user();

create table if not exists public.posts (
 id uuid primary key default gen_random_uuid(),
 user_id uuid not null references public.profiles(id) on delete cascade,
 title text not null check (char_length(title) between 1 and 120),
 body text not null check (char_length(body) between 1 and 5000),
 status text not null default 'published' check(status in ('published','hidden')),
 created_at timestamptz not null default now()
);
create table if not exists public.comments (
 id uuid primary key default gen_random_uuid(),
 post_id uuid not null references public.posts(id) on delete cascade,
 user_id uuid not null references public.profiles(id) on delete cascade,
 body text not null check(char_length(body) between 1 and 1000),
 created_at timestamptz not null default now()
);
create table if not exists public.post_images (
 id uuid primary key default gen_random_uuid(),
 post_id uuid not null references public.posts(id) on delete cascade,
 user_id uuid not null references public.profiles(id) on delete cascade,
 path text not null,
 url text not null,
 created_at timestamptz not null default now()
);

create or replace function public.is_admin()
returns boolean language sql stable security definer set search_path = public as $$
 select exists(select 1 from public.profiles where id=auth.uid() and role='admin');
$$;

alter table public.profiles enable row level security;
alter table public.posts enable row level security;
alter table public.comments enable row level security;
alter table public.post_images enable row level security;

drop policy if exists "Profiles readable" on public.profiles;
create policy "Profiles readable" on public.profiles for select using (true);
drop policy if exists "User cannot edit roles" on public.profiles;
create policy "User cannot edit roles" on public.profiles for update using (auth.uid()=id and role='user') with check (auth.uid()=id and role='user');

drop policy if exists "Published posts readable" on public.posts;
create policy "Published posts readable" on public.posts for select using (status='published' or user_id=auth.uid() or public.is_admin());
drop policy if exists "Authenticated create own posts" on public.posts;
create policy "Authenticated create own posts" on public.posts for insert to authenticated with check(user_id=auth.uid());
drop policy if exists "Owner or admin update posts" on public.posts;
create policy "Owner or admin update posts" on public.posts for update to authenticated using(user_id=auth.uid() or public.is_admin()) with check(user_id=auth.uid() or public.is_admin());
drop policy if exists "Owner or admin delete posts" on public.posts;
create policy "Owner or admin delete posts" on public.posts for delete to authenticated using(user_id=auth.uid() or public.is_admin());

drop policy if exists "Comments readable" on public.comments;
create policy "Comments readable" on public.comments for select using (exists(select 1 from public.posts p where p.id=post_id and (p.status='published' or p.user_id=auth.uid() or public.is_admin())));
drop policy if exists "Authenticated add comments" on public.comments;
create policy "Authenticated add comments" on public.comments for insert to authenticated with check(user_id=auth.uid());
drop policy if exists "Owner or admin delete comments" on public.comments;
create policy "Owner or admin delete comments" on public.comments for delete to authenticated using(user_id=auth.uid() or public.is_admin());

drop policy if exists "Images readable" on public.post_images;
create policy "Images readable" on public.post_images for select using (true);
drop policy if exists "User adds own image metadata" on public.post_images;
create policy "User adds own image metadata" on public.post_images for insert to authenticated with check(user_id=auth.uid());

-- Storage: bucket công khai để ảnh bài viết hiển thị; giới hạn 5MB ở giao diện.
insert into storage.buckets(id,name,public,file_size_limit,allowed_mime_types)
values('post-images','post-images',true,5242880,array['image/jpeg','image/png','image/webp','image/gif'])
on conflict(id) do update set public=true,file_size_limit=5242880,allowed_mime_types=excluded.allowed_mime_types;
drop policy if exists "Public read post images" on storage.objects;
create policy "Public read post images" on storage.objects for select using(bucket_id='post-images');
drop policy if exists "Users upload own folder" on storage.objects;
create policy "Users upload own folder" on storage.objects for insert to authenticated
 with check(bucket_id='post-images' and (storage.foldername(name))[1]=auth.uid()::text);
drop policy if exists "Owner or admin delete image files" on storage.objects;
create policy "Owner or admin delete image files" on storage.objects for delete to authenticated
 using(bucket_id='post-images' and ((storage.foldername(name))[1]=auth.uid()::text or public.is_admin()));

-- Sau khi tài khoản admin đã đăng ký, chạy lệnh riêng (thay email):
-- update public.profiles set role='admin' where email='email-cua-ban@example.com';
