// Live leaderboard shared by the big screen and the phones.
// Ranks players by their best score (`top`) and re-renders on every Supabase Realtime change.

const ROUNDS = 10;

export function watchLeaderboard(sb, el, { limit = 10, meId = () => null, onUpdate } = {}) {
  let lastScores = {};

  async function refresh() {
    const [{ data, error }, { count }] = await Promise.all([
      sb.from('players').select('id, nickname, top, answered')
        .order('top', { ascending: false }).order('created_at').limit(limit),
      sb.from('players').select('id', { count: 'exact', head: true }),
    ]);
    if (error) return onUpdate?.({ error });

    if (!data.length) {
      const li = document.createElement('li');
      li.className = 'empty';
      li.textContent = 'Waiting for players… scan the QR code!';
      el.replaceChildren(li);
    } else {
      el.replaceChildren(...data.map((p) => row(p, p.id === meId(), lastScores[p.id])));
    }
    lastScores = Object.fromEntries(data.map((p) => [p.id, p.top]));
    onUpdate?.({ count: count ?? 0 });
  }

  // Many answers can land at once, so batch the refreshes.
  let pending = null;
  const queueRefresh = () => { clearTimeout(pending); pending = setTimeout(refresh, 150); };

  refresh();
  sb.channel(`players-feed-${Math.random().toString(36).slice(2)}`)
    .on('postgres_changes', { event: '*', schema: 'public', table: 'players' }, queueRefresh)
    .subscribe((status) => {
      if (status === 'CHANNEL_ERROR' || status === 'TIMED_OUT') {
        onUpdate?.({ error: { message: 'Realtime disconnected. Refresh the page.' } });
      }
    });

  return { refresh };
}

function row(p, isMe, previousTop) {
  const li = document.createElement('li');
  const name = document.createElement('span');
  name.className = 'name';
  name.textContent = p.nickname;
  const status = document.createElement('span');
  status.className = 'done';
  status.textContent = p.answered > 0 && p.answered < ROUNDS ? `playing ${p.answered}/${ROUNDS}` : '';
  const pts = document.createElement('span');
  pts.className = 'pts';
  pts.textContent = p.top;
  li.append(name, status, pts);
  if (isMe) li.classList.add('me');
  if (previousTop !== undefined && previousTop !== p.top) {
    li.classList.add('flash');
    setTimeout(() => li.classList.remove('flash'), 700);
  }
  return li;
}
