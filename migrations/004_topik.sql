-- TOPIK vocabulary mode: Korean word -> English meaning, levels 1 to 6.
-- TOPIK words live in the same `words` table (so submit_answer scores them), with `level` set.
-- Konglish words keep level = null. Wrong answers for TOPIK are other meanings from the same level.

alter table public.words add column if not exists level int check (level between 1 and 6);
alter table public.words alter column wrong1 drop not null;
alter table public.words alter column wrong2 drop not null;
alter table public.words alter column wrong3 drop not null;
create index if not exists words_level_idx on public.words (level);

-- Which game a player row belongs to, so each game has its own leaderboard.
alter table public.players add column if not exists mode text not null default 'konglish'
  check (mode in ('konglish', 'topik1', 'topik2', 'topik3', 'topik4', 'topik5', 'topik6'));

insert into public.words (level, konglish, answer) values
  -- Level 1 (beginner)
  (1, '사과', 'apple'), (1, '학교', 'school'), (1, '물', 'water'), (1, '친구', 'friend'),
  (1, '가족', 'family'), (1, '책', 'book'), (1, '의자', 'chair'), (1, '시간', 'time'),
  (1, '오늘', 'today'), (1, '내일', 'tomorrow'), (1, '어제', 'yesterday'), (1, '먹다', 'to eat'),
  (1, '마시다', 'to drink'), (1, '가다', 'to go'), (1, '오다', 'to come'), (1, '크다', 'to be big'),
  (1, '작다', 'to be small'), (1, '비싸다', 'to be expensive'), (1, '병원', 'hospital'), (1, '날씨', 'weather'),
  (1, '이름', 'name'), (1, '돈', 'money'),
  -- Level 2 (beginner)
  (2, '약속', 'appointment'), (2, '여행', 'trip'), (2, '계절', 'season'), (2, '취미', 'hobby'),
  (2, '회사', 'company'), (2, '주말', 'weekend'), (2, '고향', 'hometown'), (2, '우체국', 'post office'),
  (2, '감기', 'a cold'), (2, '선물', 'gift'), (2, '연습', 'practice'), (2, '빌리다', 'to borrow'),
  (2, '바꾸다', 'to change'), (2, '기다리다', 'to wait'), (2, '늦다', 'to be late'), (2, '조용하다', 'to be quiet'),
  (2, '복잡하다', 'to be crowded'), (2, '아프다', 'to be sick'), (2, '깨끗하다', 'to be clean'), (2, '준비하다', 'to prepare'),
  -- Level 3 (intermediate)
  (3, '경험', 'experience'), (3, '환경', 'environment'), (3, '소식', 'news'), (3, '습관', 'habit'),
  (3, '실수', 'mistake'), (3, '기회', 'opportunity'), (3, '관계', 'relationship'), (3, '걱정', 'worry'),
  (3, '성격', 'personality'), (3, '예약', 'reservation'), (3, '교통', 'traffic'), (3, '자연', 'nature'),
  (3, '노력', 'effort'), (3, '정보', 'information'), (3, '결정하다', 'to decide'), (3, '이해하다', 'to understand'),
  (3, '설명하다', 'to explain'), (3, '참가하다', 'to participate'), (3, '비교하다', 'to compare'), (3, '줄이다', 'to reduce'),
  -- Level 4 (intermediate)
  (4, '경제', 'economy'), (4, '사회', 'society'), (4, '영향', 'influence'), (4, '원인', 'cause'),
  (4, '결과', 'result'), (4, '의견', 'opinion'), (4, '제안', 'proposal'), (4, '전문가', 'expert'),
  (4, '혜택', 'benefit'), (4, '갈등', 'conflict'), (4, '개발', 'development'), (4, '책임', 'responsibility'),
  (4, '발표', 'presentation'), (4, '해결하다', 'to solve'), (4, '증가하다', 'to increase'), (4, '감소하다', 'to decrease'),
  (4, '보호하다', 'to protect'), (4, '적응하다', 'to adapt'), (4, '지원하다', 'to support'), (4, '인정하다', 'to admit'),
  -- Level 5 (advanced)
  (5, '가치관', 'values (beliefs)'), (5, '편견', 'prejudice'), (5, '고정관념', 'stereotype'), (5, '과소비', 'overspending'),
  (5, '양극화', 'polarization'), (5, '저출산', 'low birth rate'), (5, '고령화', 'population aging'), (5, '대책', 'countermeasure'),
  (5, '부작용', 'side effect'), (5, '논란', 'controversy'), (5, '공감하다', 'to empathize'), (5, '촉진하다', 'to promote'),
  (5, '억제하다', 'to suppress'), (5, '유발하다', 'to trigger'), (5, '모색하다', 'to seek (a solution)'), (5, '지속하다', 'to sustain'),
  (5, '과도하다', 'to be excessive'), (5, '취약하다', 'to be vulnerable'), (5, '시사하다', 'to imply'), (5, '획일적', 'uniform (one-size-fits-all)'),
  -- Level 6 (advanced)
  (6, '경각심', 'sense of alarm'), (6, '상생', 'mutual prosperity'), (6, '귀감', 'role model'), (6, '역량', 'capability'),
  (6, '맹점', 'blind spot'), (6, '이면', 'hidden side'), (6, '파급 효과', 'ripple effect'), (6, '표방하다', 'to advocate'),
  (6, '답습하다', 'to blindly follow (old ways)'), (6, '간과하다', 'to overlook'), (6, '함양하다', 'to cultivate'), (6, '상쇄하다', 'to offset'),
  (6, '왜곡하다', 'to distort'), (6, '규명하다', 'to get to the bottom of'), (6, '고취하다', 'to instill'), (6, '박탈하다', 'to deprive'),
  (6, '불가피하다', 'to be inevitable'), (6, '미흡하다', 'to be insufficient'), (6, '전락하다', 'to fall (into a worse state)'), (6, '막론하다', 'regardless of');
