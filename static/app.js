const $ = id => document.getElementById(id);
function setMetric(name, value) {
  const safe = Math.max(0, Math.min(100, Number(value) || 0));
  $(name).textContent = `${safe.toFixed(1)}%`;
  $(`${name}-bar`).style.width = `${safe}%`;
}
async function refresh() {
  try {
    const response = await fetch('/api/metrics', {cache: 'no-store'});
    if (!response.ok) throw new Error('API unavailable');
    const m = await response.json();
    $('hostname').textContent = m.hostname || 'unknown';
    setMetric('cpu', m.cpu_percent); setMetric('memory', m.memory_percent); setMetric('disk', m.disk_percent);
    $('uptime').textContent = m.uptime || '--';
    $('agent').textContent = m.status || 'unknown';
    $('timestamp').textContent = m.timestamp ? new Date(m.timestamp).toLocaleTimeString() : '--';
    $('updated').textContent = m.timestamp ? `Updated ${new Date(m.timestamp).toLocaleString()}` : 'Waiting for metrics';
    $('services').innerHTML = '';
    (m.services || []).forEach(s => {
      const row = document.createElement('div'); row.className = 'service';
      const name = document.createElement('span'); name.textContent = s.name;
      const status = document.createElement('span'); status.className = `pill ${s.status === 'active' ? '' : 'bad'}`; status.textContent = s.status;
      row.append(name, status); $('services').append(row);
    });
    if (!(m.services || []).length) $('services').textContent = 'Service checks are unavailable in this container environment.';
  } catch (e) { $('agent').textContent = 'API unavailable'; console.error(e); }
}
refresh(); setInterval(refresh, 10000);
