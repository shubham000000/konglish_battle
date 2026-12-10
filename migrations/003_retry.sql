-- Retry: a player can play again; the leaderboard keeps their best score.

alter table public.players add column if not exists best int not null default 0;
alter table public.players add column if not exists top int generated always as (greatest(best, score)) stored;

create index if not exists players_top_idx on public.players (top desc);

-- New players must start from zero (best included).
drop policy if exists "anyone joins at 0" on public.players;
create policy "anyone joins at 0" on public.players for insert to anon, authenticated
  with check (score = 0 and answered = 0 and best = 0);

-- Start a new attempt: keep the best score, reset the current one, forget past answers.
create or replace function public.restart_player(p_player uuid)
returns void
language plpgsql
security definer
set search_path = public
as $$
begin
  delete from answers where player_id = p_player;
  update players
     set best = greatest(best, score),
         score = 0,
         answered = 0
   where id = p_player;
end;
$$;

revoke all on function public.restart_player(uuid) from public;
grant execute on function public.restart_player(uuid) to anon, authenticated;
