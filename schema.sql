-- EgyLancer starting schema for a future Supabase project.
-- Review access policies, country/KYC verification and payment compliance before production.
-- Apply only to a NEW Supabase project; this is not connected to the prototype.

create extension if not exists pgcrypto;

do $$ begin create type public.app_role as enum ('client','freelancer','admin'); exception when duplicate_object then null; end $$;
do $$ begin create type public.freelancer_tier as enum ('rising','seasoned'); exception when duplicate_object then null; end $$;
do $$ begin create type public.queue_state as enum ('available','negotiating','busy','paused'); exception when duplicate_object then null; end $$;
do $$ begin create type public.order_state as enum ('negotiation','funding_pending','in_progress','review','completed','disputed','cancelled','refunded'); exception when duplicate_object then null; end $$;
do $$ begin create type public.payout_state as enum ('requested','reviewing','paid','rejected'); exception when duplicate_object then null; end $$;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  role public.app_role not null default 'client',
  display_name text not null,
  country_code char(2),
  verification_status text not null default 'not_submitted' check (verification_status in ('not_submitted','pending','approved','rejected')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.categories (
  id uuid primary key default gen_random_uuid(),
  slug text unique not null,
  name_ar text not null,
  name_en text not null,
  created_at timestamptz not null default now()
);

create table if not exists public.freelancer_profiles (
  user_id uuid primary key references public.profiles(id) on delete cascade,
  category_id uuid references public.categories(id),
  bio text not null default '',
  skills text[] not null default '{}',
  tier public.freelancer_tier not null default 'rising',
  queue_state public.queue_state not null default 'paused',
  standard_rate_usd numeric(12,2) not null default 0 check (standard_rate_usd >= 0),
  commission_percent numeric(5,2) not null default 15 check (commission_percent between 15 and 50),
  successful_orders integer not null default 0 check (successful_orders >= 0),
  average_rating numeric(3,2) not null default 0 check (average_rating between 0 and 5),
  queue_joined_at timestamptz,
  previous_queue_position integer,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.jobs (
  id uuid primary key default gen_random_uuid(),
  client_id uuid not null references public.profiles(id),
  category_id uuid references public.categories(id),
  title text not null,
  description text not null,
  budget_min_usd numeric(12,2),
  budget_max_usd numeric(12,2),
  status text not null default 'open' check (status in ('open','in_progress','completed','cancelled')),
  created_at timestamptz not null default now()
);

create table if not exists public.orders (
  id uuid primary key default gen_random_uuid(),
  job_id uuid references public.jobs(id),
  client_id uuid not null references public.profiles(id),
  freelancer_id uuid not null references public.profiles(id),
  title text not null,
  amount_usd numeric(12,2) not null check (amount_usd > 0),
  commission_percent numeric(5,2) not null default 15 check (commission_percent between 15 and 50),
  state public.order_state not null default 'negotiation',
  negotiation_deadline timestamptz,
  completed_at timestamptz,
  created_at timestamptz not null default now()
);

create table if not exists public.messages (
  id uuid primary key default gen_random_uuid(),
  order_id uuid not null references public.orders(id) on delete cascade,
  sender_id uuid not null references public.profiles(id),
  body text not null,
  attachment_path text,
  created_at timestamptz not null default now()
);

create table if not exists public.reviews (
  id uuid primary key default gen_random_uuid(),
  order_id uuid unique not null references public.orders(id),
  client_id uuid not null references public.profiles(id),
  freelancer_id uuid not null references public.profiles(id),
  stars integer not null check (stars between 1 and 5),
  review_text text not null default '',
  created_at timestamptz not null default now()
);

create table if not exists public.ledger_entries (
  id uuid primary key default gen_random_uuid(),
  order_id uuid references public.orders(id),
  user_id uuid references public.profiles(id),
  entry_type text not null check (entry_type in ('client_deposit','platform_commission','freelancer_payout','refund','adjustment')),
  amount_usd numeric(12,2) not null,
  external_reference text,
  created_at timestamptz not null default now()
);

create table if not exists public.payout_requests (
  id uuid primary key default gen_random_uuid(),
  freelancer_id uuid not null references public.profiles(id),
  method text not null check (method in ('vodafone_cash','etisalat_cash','orange_cash','we_pay','instapay','paypal')),
  destination_encrypted text not null,
  amount_usd numeric(12,2) not null check (amount_usd > 0),
  exchange_rate numeric(12,4),
  amount_egp numeric(14,2),
  state public.payout_state not null default 'requested',
  receipt_path text,
  reviewed_by uuid references public.profiles(id),
  created_at timestamptz not null default now(),
  paid_at timestamptz
);

create table if not exists public.disputes (
  id uuid primary key default gen_random_uuid(),
  order_id uuid unique not null references public.orders(id),
  opened_by uuid not null references public.profiles(id),
  reason text not null,
  resolution text check (resolution in ('refund_client','release_freelancer')),
  resolved_by uuid references public.profiles(id),
  resolved_at timestamptz,
  created_at timestamptz not null default now()
);

create or replace function public.is_admin()
returns boolean language sql stable security definer set search_path = public
as $$ select exists(select 1 from public.profiles p where p.id = auth.uid() and p.role = 'admin') $$;

create or replace function public.guard_profile_role_change()
returns trigger language plpgsql security definer set search_path = public
as $$
begin
  if new.role is distinct from old.role
     and not public.is_admin()
     and coalesce(auth.role(), '') <> 'service_role' then
    raise exception 'Only an administrator may change a profile role'
      using errcode = '42501';
  end if;
  return new;
end;
$$;

drop trigger if exists profiles_role_guard on public.profiles;
create trigger profiles_role_guard
before update of role on public.profiles
for each row execute function public.guard_profile_role_change();

create or replace function public.expected_queue_position(current_position integer, selected_commission numeric)
returns integer language sql immutable
as $$ select greatest(1, round(current_position / (selected_commission / 15.0))::integer) $$;

alter table public.profiles enable row level security;
alter table public.categories enable row level security;
alter table public.freelancer_profiles enable row level security;
alter table public.jobs enable row level security;
alter table public.orders enable row level security;
alter table public.messages enable row level security;
alter table public.reviews enable row level security;
alter table public.ledger_entries enable row level security;
alter table public.payout_requests enable row level security;
alter table public.disputes enable row level security;

create policy "profiles readable by signed-in users" on public.profiles for select to authenticated using (true);
create policy "users insert own profile" on public.profiles for insert to authenticated with check (id = auth.uid() and role <> 'admin');
create policy "users update own non-role fields" on public.profiles for update to authenticated using (id = auth.uid() or public.is_admin()) with check (id = auth.uid() or public.is_admin());
create policy "categories are public" on public.categories for select to anon, authenticated using (true);
create policy "freelancer profiles visible to signed-in users" on public.freelancer_profiles for select to authenticated using (true);
create policy "freelancers manage own profile" on public.freelancer_profiles for insert to authenticated with check (user_id = auth.uid());
create policy "freelancers update own profile or admin" on public.freelancer_profiles for update to authenticated using (user_id = auth.uid() or public.is_admin()) with check (user_id = auth.uid() or public.is_admin());
create policy "open jobs readable" on public.jobs for select to authenticated using (status = 'open' or client_id = auth.uid() or public.is_admin());
create policy "clients create jobs" on public.jobs for insert to authenticated with check (client_id = auth.uid());
create policy "clients or admin update jobs" on public.jobs for update to authenticated using (client_id = auth.uid() or public.is_admin()) with check (client_id = auth.uid() or public.is_admin());
create policy "order parties and admins read orders" on public.orders for select to authenticated using (client_id = auth.uid() or freelancer_id = auth.uid() or public.is_admin());
create policy "order parties create orders" on public.orders for insert to authenticated with check (client_id = auth.uid() or public.is_admin());
create policy "order parties and admins update orders" on public.orders for update to authenticated using (client_id = auth.uid() or freelancer_id = auth.uid() or public.is_admin()) with check (client_id = auth.uid() or freelancer_id = auth.uid() or public.is_admin());
create policy "order parties read messages" on public.messages for select to authenticated using (exists(select 1 from public.orders o where o.id = order_id and (o.client_id = auth.uid() or o.freelancer_id = auth.uid() or public.is_admin())));
create policy "participants send messages" on public.messages for insert to authenticated with check (sender_id = auth.uid() and exists(select 1 from public.orders o where o.id = order_id and (o.client_id = auth.uid() or o.freelancer_id = auth.uid())));
create policy "reviews visible to signed-in users" on public.reviews for select to authenticated using (true);
create policy "clients review completed orders" on public.reviews for insert to authenticated with check (client_id = auth.uid() and exists(select 1 from public.orders o where o.id = order_id and o.client_id = auth.uid() and o.state = 'completed'));
create policy "ledger parties and admins read entries" on public.ledger_entries for select to authenticated using (user_id = auth.uid() or public.is_admin());
create policy "freelancers and admins read payouts" on public.payout_requests for select to authenticated using (freelancer_id = auth.uid() or public.is_admin());
create policy "freelancers request own payout" on public.payout_requests for insert to authenticated with check (freelancer_id = auth.uid());
create policy "admins update payouts" on public.payout_requests for update to authenticated using (public.is_admin()) with check (public.is_admin());
create policy "dispute parties and admins read" on public.disputes for select to authenticated using (opened_by = auth.uid() or public.is_admin() or exists(select 1 from public.orders o where o.id = order_id and (o.client_id = auth.uid() or o.freelancer_id = auth.uid())));
create policy "order parties open disputes" on public.disputes for insert to authenticated with check (opened_by = auth.uid() and exists(select 1 from public.orders o where o.id = order_id and (o.client_id = auth.uid() or o.freelancer_id = auth.uid())));
create policy "admins resolve disputes" on public.disputes for update to authenticated using (public.is_admin()) with check (public.is_admin());

-- Private storage; do not make identity or receipt documents public.
insert into storage.buckets (id, name, public) values ('kyc-private','kyc-private',false) on conflict (id) do nothing;
insert into storage.buckets (id, name, public) values ('payment-receipts-private','payment-receipts-private',false) on conflict (id) do nothing;
create policy "users upload own KYC folder" on storage.objects for insert to authenticated with check (bucket_id = 'kyc-private' and (storage.foldername(name))[1] = auth.uid()::text);
create policy "users read own KYC folder, admins review" on storage.objects for select to authenticated using (bucket_id = 'kyc-private' and ((storage.foldername(name))[1] = auth.uid()::text or public.is_admin()));
create policy "admins manage receipt files" on storage.objects for all to authenticated using (bucket_id = 'payment-receipts-private' and public.is_admin()) with check (bucket_id = 'payment-receipts-private' and public.is_admin());

insert into public.categories (slug,name_ar,name_en) values
  ('web-development','تطوير الويب','Web development'),
  ('graphic-design','التصميم الجرافيكي','Graphic design'),
  ('mobile-apps','تطبيقات الهاتف','Mobile apps'),
  ('writing','الكتابة والتحرير','Writing & editing')
on conflict (slug) do nothing;
