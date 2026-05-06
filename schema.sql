-- Finance Tracker schema dump
-- Run this in Supabase SQL editor.

-- Enable extension for UUID generation.
create extension if not exists pgcrypto;

-- Accounts table
create table if not exists public.accounts (
  id uuid default gen_random_uuid() primary key,
  user_id uuid references auth.users(id) on delete cascade not null,
  name text not null,
  created_at timestamptz default now() not null
);

alter table public.accounts enable row level security;

drop policy if exists "Users can only access their own accounts" on public.accounts;
create policy "Users can only access their own accounts"
on public.accounts
for all
using (auth.uid() = user_id)
with check (auth.uid() = user_id);

-- Transactions table
create table if not exists public.transactions (
  id uuid default gen_random_uuid() primary key,
  account_id uuid references public.accounts(id) on delete cascade not null,
  user_id uuid references auth.users(id) on delete cascade not null,
  type text check (type in ('check_in', 'check_out')) not null,
  title text not null,
  amount numeric(12, 2) not null,
  note text,
  created_at timestamptz default now() not null
);

alter table public.transactions enable row level security;

drop policy if exists "Users can only access their own transactions" on public.transactions;
create policy "Users can only access their own transactions"
on public.transactions
for all
using (auth.uid() = user_id)
with check (auth.uid() = user_id);

