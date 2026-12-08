-- 怪談図鑑: 怖さレベル投票のためのテーブル。Supabase の SQL Editor に貼って実行します。
create table if not exists public.votes (
  item_id   text not null check (char_length(item_id) between 1 and 64),
  voter_id  uuid not null default auth.uid() references auth.users(id) on delete cascade,
  score     smallint not null check (score between 1 and 5),
  updated_at timestamptz not null default now(),
  primary key (item_id, voter_id)
);
alter table public.votes enable row level security;
grant select, insert, update on public.votes to authenticated;
create policy "read own votes"   on public.votes for select using (voter_id = auth.uid());
create policy "insert own votes" on public.votes for insert with check (voter_id = auth.uid());
create policy "update own votes" on public.votes for update using (voter_id = auth.uid()) with check (voter_id = auth.uid());

-- 項目ごとの平均と票数(個々の票は見せず、集計だけを公開する)
create or replace view public.item_scores as
  select item_id, round(avg(score)::numeric, 2) as avg_score, count(*) as votes
  from public.votes group by item_id;
grant select on public.item_scores to anon, authenticated;
