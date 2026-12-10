// Live leaderboard shared by the big screen and the phones.
// Ranks players by their best score (`top`) and re-renders on every Supabase Realtime change.
// Pass `mode` (a function returning e.g. 'konglish' or 'topik3') to show one game only;
// without it, every game is shown with a label.

const ROUNDS = 10;

const LABELS = { konglish: 'Konglish' };
const label = (mode) => LABELS[mode] ?? mode.replace('topik', 'TOPIK ');

export function watchLeaderboard(sb, el, { limit = 10, meId = () => null, mode = null, onUpdate } = {}) {
  let lastScores = {};

  async function refresh() {
    const m = mode?.();
    let list = sb.from('players').select('id, nickname, top, answered, mode');
    let total = sb.from('players').select('id', { count: 'exact', head: true });
    if (m) { list = list.eq('mode', m); total = total.eq('mode', m); }
    const [{ data, error }, { count }] = await Promise.all([
      list.order('top', { ascending: false }).order('created_at').limit(limit),
      total,
    ]);
    if (error) return onUpdate?.({ error });

    if (!data.length) {
      const li = document.createElement('li');
      li.className = 'empty';
      li.textContent = 'Waiting for players… scan the QR code!';
      el.replaceChildren(li);
    } else {
      el.replaceChildren(...data.map((p) => row(p, p.id === meId(), lastScores[p.id], !m)));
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

function row(p, isMe, previousTop, showMode) {
  const li = document.createElement('li');
  const name = document.createElement('span');
  name.className = 'name';
  name.textContent = p.nickname;
  if (showMode && p.mode) {
    const tag = document.createElement('span');
    tag.className = 'tag';
    tag.textContent = label(p.mode);
    name.append(' ', tag);
  }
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
