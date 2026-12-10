-- Konglish Battle: paste this whole file into Supabase → SQL Editor → Run.
-- WARNING: it drops and recreates the game tables, so running it again wipes all players and scores.

drop table if exists public.answers, public.players, public.words cascade;

-- Words: one right answer and three joke wrong answers
create table public.words (
  id       bigint generated always as identity primary key,
  konglish text not null,
  answer   text not null,
  wrong1   text not null,
  wrong2   text not null,
  wrong3   text not null,
  note     text
);

-- Players: one row per phone; score goes up as they answer
create table public.players (
  id         uuid primary key default gen_random_uuid(),
  nickname   text not null check (char_length(nickname) between 1 and 20),
  score      int  not null default 0,
  answered   int  not null default 0,
  created_at timestamptz not null default now()
);

-- Answers: stops anyone scoring twice on the same word
create table public.answers (
  player_id uuid   not null references public.players on delete cascade,
  word_id   bigint not null references public.words on delete cascade,
  correct   boolean not null,
  primary key (player_id, word_id)
);

alter table public.words   enable row level security;
alter table public.players enable row level security;
alter table public.answers enable row level security;

grant select on public.words   to anon, authenticated;
grant select, insert on public.players to anon, authenticated;

create policy "anyone reads words"   on public.words   for select to anon, authenticated using (true);
create policy "anyone reads players" on public.players for select to anon, authenticated using (true);
create policy "anyone joins at 0"    on public.players for insert to anon, authenticated
  with check (score = 0 and answered = 0);
-- No policies on answers and no UPDATE policy on players:
-- scores change only through submit_answer(), which checks the answer on the server.

create or replace function public.submit_answer(p_player uuid, p_word bigint, p_choice text)
returns boolean
language plpgsql
security definer
set search_path = public
as $$
declare
  v_correct boolean;
  v_new     int;
begin
  select answer = p_choice into v_correct from words where id = p_word;
  if v_correct is null then
    raise exception 'unknown word %', p_word;
  end if;

  insert into answers (player_id, word_id, correct)
  values (p_player, p_word, v_correct)
  on conflict do nothing;
  get diagnostics v_new = row_count;

  if v_new = 1 then
    update players
       set answered = answered + 1,
           score    = score + case when v_correct then 100 else 0 end
     where id = p_player;
  end if;

  return v_correct;
end;
$$;

revoke all on function public.submit_answer(uuid, bigint, text) from public;
grant execute on function public.submit_answer(uuid, bigint, text) to anon, authenticated;

-- Realtime: push every players change to the big screen
do $$
begin
  alter publication supabase_realtime add table public.players;
exception when duplicate_object then null;
end $$;

-- Seed words (the wrong answers are where the jokes go)
insert into public.words (konglish, answer, wrong1, wrong2, wrong3, note) values
  ('핸드폰',   'cell phone',         'hand phone',     'smart call',       'mobile hand',      'Americans say cell phone; Brits say mobile.'),
  ('아이쇼핑', 'window shopping',    'eye shopping',   'look buying',      'glass shopping',   'Browsing without buying anything.'),
  ('셀카',     'selfie',             'self camera',    'me-pic',           'face shot',        'Short for "self camera".'),
  ('노트북',   'laptop',             'notebook',       'paper computer',   'lap book',         'In English, a notebook is usually made of paper.'),
  ('서비스',   'on the house',       'service',        'free bonus gift',  'the house special','Something the restaurant gives you for free.'),
  ('파이팅',   'you can do it!',     'fighting!',      'punch on!',        'go fight win!',    'A cheer, not an invitation to brawl.'),
  ('원샷',     'bottoms up',         'one shot',       'single bullet',    'drink gun',        'Down the whole glass in one go.'),
  ('샤프',     'mechanical pencil',  'sharp',          'pointy stick',     'ever-pen',         'From the old "Ever-Sharp" pencil brand.'),
  ('스킨십',   'physical affection', 'skinship',       'skin boat',        'touch contract',   'Hugging, holding hands. "Skinship" isn''t an English word.'),
  ('오토바이', 'motorcycle',         'auto bike',      'motor auto',       'by-auto',          'From Japanese "ōtobai" (auto + bicycle).'),
  ('에어컨',   'air conditioner',    'air con',        'cold wind box',    'aero cooler',      'Brits and Aussies do say "aircon", so this one is close.'),
  ('개그맨',   'comedian',           'gag man',        'joke man',         'funny guy-ster',   'A gag is a single joke, not a job.'),
  ('사인',     'autograph',          'sign',           'name drawing',     'hand stamp',       'Celebrities sign an autograph.'),
  ('헬스',     'going to the gym',   'doing health',   'muscle club',      'health hall',      '"I do health" sounds like you''re a doctor.'),
  ('아파트',   'apartment',          'apart',          'a-part',           'home tower',       'Shortened from "apartment".');
