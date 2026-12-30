-- TL LAUNDRY Customer Database
-- Secure setup for the existing Supabase project.
-- Public client uses only the publishable key. Never place a Secret/service_role key in config.js.

create schema if not exists private;
revoke all on schema private from public, anon, authenticated;
grant usage on schema private to authenticated;

create table if not exists private.allowed_users (
  email text primary key,
  is_active boolean not null default true,
  note text,
  created_at timestamptz not null default now()
);
revoke all on private.allowed_users from public, anon, authenticated;

insert into private.allowed_users(email, note)
values ('natchapol.jaikla@gmail.com', 'Initial dashboard owner')
on conflict (email) do update set is_active = true;

create or replace function private.is_allowed_customer_user()
returns boolean
language sql
stable
security definer
set search_path = pg_catalog
as $$
  select exists (
    select 1 from private.allowed_users au
    where au.email = lower(coalesce(auth.jwt() ->> 'email', ''))
      and au.is_active = true
  );
$$;

revoke all on function private.is_allowed_customer_user() from public, anon;
grant execute on function private.is_allowed_customer_user() to authenticated;

create table if not exists public.customer_sales (
  source_row_id text primary key,
  item_iv text,
  invoice_no text not null,
  invoice_date date,
  collection_status text,
  collection_date date,
  receipt_no text,
  quote_no text,
  customer_code text not null,
  customer_name text,
  product_code text,
  product_name text,
  quantity numeric(18,3) not null default 0,
  unit_price numeric(18,8) not null default 0,
  total_ex_vat numeric(18,8) not null default 0,
  cost_sheet numeric(18,8) not null default 0,
  grand_total numeric(18,8) not null default 0,
  ebida_ttd numeric(18,8) not null default 0,
  rate_com_pct numeric(18,8) not null default 0,
  commission_total numeric(18,8) not null default 0,
  commission_svc_50 numeric(18,8) not null default 0,
  vat_7 numeric(18,8) not null default 0,
  amount_inc_vat numeric(18,8) not null default 0,
  updated_at timestamptz not null default now()
);

create index if not exists customer_sales_customer_code_idx on public.customer_sales(customer_code);
create index if not exists customer_sales_invoice_no_idx on public.customer_sales(invoice_no);
create index if not exists customer_sales_invoice_date_idx on public.customer_sales(invoice_date);

create table if not exists public.customer_import_runs (
  id uuid primary key default gen_random_uuid(),
  file_name text not null,
  row_count integer not null default 0,
  invoice_count integer not null default 0,
  total_inc_vat numeric(18,8) not null default 0,
  created_by uuid not null references auth.users(id),
  created_at timestamptz not null default now()
);

alter table public.customer_sales enable row level security;
alter table public.customer_import_runs enable row level security;
revoke all on public.customer_sales from anon;
revoke all on public.customer_import_runs from anon;
grant select, insert, update on public.customer_sales to authenticated;
grant select, insert on public.customer_import_runs to authenticated;

drop policy if exists "approved users read customer sales" on public.customer_sales;
create policy "approved users read customer sales" on public.customer_sales
for select to authenticated using (private.is_allowed_customer_user());

drop policy if exists "approved users insert customer sales" on public.customer_sales;
create policy "approved users insert customer sales" on public.customer_sales
for insert to authenticated with check (private.is_allowed_customer_user());

drop policy if exists "approved users update customer sales" on public.customer_sales;
create policy "approved users update customer sales" on public.customer_sales
for update to authenticated using (private.is_allowed_customer_user())
with check (private.is_allowed_customer_user());

drop policy if exists "approved users read import runs" on public.customer_import_runs;
create policy "approved users read import runs" on public.customer_import_runs
for select to authenticated using (private.is_allowed_customer_user());

drop policy if exists "approved users insert own import run" on public.customer_import_runs;
create policy "approved users insert own import run" on public.customer_import_runs
for insert to authenticated
with check (private.is_allowed_customer_user() and created_by = (select auth.uid()));
