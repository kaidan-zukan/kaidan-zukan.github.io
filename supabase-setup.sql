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


-- 怪談図鑑: ページごとの閲覧数(個人情報は記録しない)。Supabase の SQL Editor に貼って実行します。
-- 記録するのは「ページ名・日付・回数」だけです。IPアドレスや利用者IDは保存しません。
create table if not exists public.page_views (
  path  text not null check (path ~ '^[a-z0-9-]{1,64}$'),
  day   date not null default ((now() at time zone 'Asia/Tokyo')::date),
  count bigint not null default 0,
  primary key (path, day)
);
alter table public.page_views enable row level security;
-- 読者は表を直接読み書きできない(ポリシーなし)。数を1つ増やす関数だけを呼べる。
revoke all on public.page_views from anon, authenticated;

create or replace function public.increment_view(p text)
returns void
language plpgsql
security definer
set search_path = public
as $$
begin
  if p is null or p !~ '^[a-z0-9-]{1,64}$' then
    return;
  end if;
  insert into public.page_views as v (path, day, count)
  values (p, (now() at time zone 'Asia/Tokyo')::date, 1)
  on conflict (path, day) do update set count = v.count + 1;
end;
$$;
revoke all on function public.increment_view(text) from public;
grant execute on function public.increment_view(text) to anon, authenticated;

-- 管理用の集計(ダッシュボードのSQL Editorで見る。読者には公開しない)
create or replace view public.page_view_totals
with (security_invoker = true) as
  select path, sum(count) as total, max(day) as last_day
  from public.page_views group by path order by total desc;
revoke all on public.page_view_totals from anon, authenticated;
