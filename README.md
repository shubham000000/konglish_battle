# Konglish Battle ⚔️

Everyone in the room scans a QR code and races to guess what Konglish words like 아이쇼핑 or 핸드폰 are called in real English, with a live leaderboard on the big screen.

| Page | Who | What |
|---|---|---|
| `/` ([index.html](index.html)) | Phones | Nickname, pick **Konglish Battle** or **TOPIK vocabulary level 1–6**, answer 10 questions, then score, rank, live leaderboard and **Try again** |
| `/screen.html` ([screen.html](screen.html)) | Big screen | QR code, plus a leaderboard that updates live through Supabase Realtime |

## Supabase

- **Postgres:** `words` (Konglish plus 1 right and 3 joke answers) and `players` (nickname, score).
- **RPC `submit_answer`:** checks the answer on the server and adds 100 points, once per word.
- **RPC `restart_player`:** starts a new attempt and keeps the player's best score (`top`) on the leaderboard.
- **Realtime:** every change to `players` is pushed to the big screen.

## Setup

1. Create a Supabase project. In **SQL Editor**, run [schema.sql](schema.sql), then each file in [migrations/](migrations/) in order (more words, retry with best score, TOPIK vocabulary).
2. From **Project Settings → API**, copy the Project URL and the anon key into [config.js](config.js).
3. Run it locally: `python3 -m http.server 5173`, then open http://localhost:5173 and http://localhost:5173/screen.html.
4. Deploy: push to GitHub, then in Vercel choose **Add New → Project**, pick the repo, and set **Framework Preset: Other**.
5. On the projector, open `https://<your-app>.vercel.app/screen.html`.

Locally, the QR code points at `localhost`, which phones can't open. Use the Vercel link, or add `?url=http://<your-laptop-ip>:5173/` to the screen page.

## Reset between rounds

```sql
truncate public.players cascade;
```
