-- TL LAUNDRY Customer Database
-- Run this script once in Supabase SQL Editor.
-- Only signed-in users can read or update customer records.

create extension if not exists pgcrypto;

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
  unit_price numeric(18,2) not null default 0,
  total_ex_vat numeric(18,2) not null default 0,
  cost_sheet numeric(18,2) not null default 0,
  grand_total numeric(18,2) not null default 0,
  ebida_ttd numeric(18,2) not null default 0,
  rate_com_pct numeric(12,4) not null default 0,
  commission_total numeric(18,2) not null default 0,
  commission_svc_50 numeric(18,2) not null default 0,
  vat_7 numeric(18,2) not null default 0,
  amount_inc_vat numeric(18,2) not null default 0,
  updated_at timestamptz not null default now()
);

create index if not exists customer_sales_customer_code_idx
  on public.customer_sales(customer_code);
create index if not exists customer_sales_invoice_no_idx
  on public.customer_sales(invoice_no);
create index if not exists customer_sales_invoice_date_idx
  on public.customer_sales(invoice_date);

create table if not exists public.customer_import_runs (
  id uuid primary key default gen_random_uuid(),
  file_name text not null,
  row_count integer not null default 0,
  invoice_count integer not null default 0,
  total_inc_vat numeric(18,2) not null default 0,
  created_by uuid not null references auth.users(id),
  created_at timestamptz not null default now()
);

alter table public.customer_sales enable row level security;
alter table public.customer_import_runs enable row level security;

revoke all on public.customer_sales from anon;
revoke all on public.customer_import_runs from anon;
grant select, insert, update on public.customer_sales to authenticated;
grant select, insert on public.customer_import_runs to authenticated;

drop policy if exists "signed in users can read customer sales" on public.customer_sales;
create policy "signed in users can read customer sales"
  on public.customer_sales for select to authenticated
  using ((select auth.uid()) is not null);

drop policy if exists "signed in users can insert customer sales" on public.customer_sales;
create policy "signed in users can insert customer sales"
  on public.customer_sales for insert to authenticated
  with check ((select auth.uid()) is not null);

drop policy if exists "signed in users can update customer sales" on public.customer_sales;
create policy "signed in users can update customer sales"
  on public.customer_sales for update to authenticated
  using ((select auth.uid()) is not null)
  with check ((select auth.uid()) is not null);

drop policy if exists "signed in users can read import history" on public.customer_import_runs;
create policy "signed in users can read import history"
  on public.customer_import_runs for select to authenticated
  using ((select auth.uid()) is not null);

drop policy if exists "users can record their own imports" on public.customer_import_runs;
create policy "users can record their own imports"
  on public.customer_import_runs for insert to authenticated
  with check (created_by = (select auth.uid()));
