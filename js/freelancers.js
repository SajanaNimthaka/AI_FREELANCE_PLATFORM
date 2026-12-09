loadPage('freelancers.php', (list, app) => {
  const levels = [...new Set(list.map(f => f.availability))];
  app.innerHTML = `
    <div class="page-head"><div><h1>AI Freelancers</h1><p class="subtitle" id="count"></p></div></div>
    <div class="filters">
      <input type="text" id="search" placeholder="Search name, location or skill…">
      <select id="avail"><option value="">Any availability</option>
        ${levels.map(l => `<option>${esc(l)}</option>`).join('')}</select>
    </div>
    <div class="grid cols-3" id="list"></div>`;

  function draw() {
    const q = document.getElementById('search').value.toLowerCase();
    const av = document.getElementById('avail').value;
    const rows = list.filter(f =>
      (!av || f.availability === av) &&
      (f.full_name + ' ' + (f.location || '') + ' ' + f.skills.join(' ')).toLowerCase().includes(q));
    document.getElementById('count').textContent = `${rows.length} of ${list.length} freelancers`;
    document.getElementById('list').innerHTML = rows.map(f => `
      <div class="card">
        <div style="display:flex;justify-content:space-between;gap:8px">
          <h2 style="margin:0">${esc(f.full_name)}</h2>${badge(f.availability)}
        </div>
        <div class="small" style="margin-bottom:8px">${esc(f.location || 'Remote')}</div>
        <p class="small" style="color:inherit">${esc(shorten(f.bio, 120))}</p>
        <p><strong>${money(f.hourly_rate)}</strong>/hr · ${esc(f.experience_years)} yrs experience</p>
        <div class="chips" style="margin-bottom:10px">
          ${f.skills.map(s => `<span class="badge light">${esc(s)}</span>`).join('') || '<span class="small">No skills listed</span>'}
        </div>
        <div>Rating: <strong>${f.avg_rating ?? '—'}</strong> ★</div>
      </div>`).join('') || '<div class="empty">No freelancers found</div>';
  }
  document.getElementById('search').addEventListener('input', draw);
  document.getElementById('avail').addEventListener('change', draw);
  draw();
});
