loadPage('freelancers.php', (list, app, user) => {
  const levels = [...new Set(list.map(f => f.availability))];

  const selfBar = user.role === 'freelancer' ? `
    <div class="card" style="margin-bottom:16px">
      <div class="card-head" style="margin-bottom:10px">
        <h2>My Availability &amp; LKR Rate</h2>
        ${badge(user.availability || 'Available')}
      </div>
      <form id="selfAvailForm" class="filters" style="margin-bottom:0">
        <select id="myAvail">
          ${['Available', 'Busy', 'Not Available'].map(a =>
            `<option value="${a}" ${a === user.availability ? 'selected' : ''}>${a}</option>`).join('')}
        </select>
        <input type="number" id="myRate" min="0" step="500" value="${Number(user.hourly_rate || 0)}" placeholder="Hourly rate (LKR)">
        <button type="submit" class="btn sm" id="saveAvailBtn">Save Changes</button>
      </form>
    </div>` : '';

  app.innerHTML = `
    <div class="page-head">
      <div><h1>AI Freelancers</h1><p class="subtitle" id="count"></p></div>
    </div>
    ${selfBar}
    <div class="filters">
      <input type="text" id="search" placeholder="Search name, location or skill...">
      <select id="avail"><option value="">Any Availability</option>
        ${levels.map(l => `<option value="${esc(l)}">${esc(l)}</option>`).join('')}</select>
    </div>
    <div class="grid cols-3" id="list"></div>`;

  const selfForm = document.getElementById('selfAvailForm');
  if (selfForm) {
    selfForm.addEventListener('submit', async (e) => {
      e.preventDefault();
      const btn = document.getElementById('saveAvailBtn');
      btn.disabled = true;
      try {
        await api('freelancers.php', {
          method: 'POST',
          body: {
            availability: document.getElementById('myAvail').value,
            hourly_rate: document.getElementById('myRate').value,
          },
        });
        toast('Profile availability updated');
        location.reload();
      } catch (err) {
        toast(err.message, true);
        btn.disabled = false;
      }
    });
  }

  function draw() {
    const q = document.getElementById('search').value.toLowerCase();
    const av = document.getElementById('avail').value;
    const rows = list.filter(f =>
      (!av || f.availability === av) &&
      (f.full_name + ' ' + (f.location || '') + ' ' + f.skills.join(' ')).toLowerCase().includes(q));
    document.getElementById('count').textContent = `${rows.length} of ${list.length} freelancers`;

    document.getElementById('list').innerHTML = rows.map(f => `
      <div class="card" style="display:flex;flex-direction:column;justify-content:space-between;gap:12px">
        <div>
          <div style="display:flex;justify-content:space-between;align-items:flex-start;gap:10px;margin-bottom:8px">
            <div style="display:flex;align-items:center;gap:10px">
              <span class="avatar teal">${esc(initials(f.full_name))}</span>
              <div>
                <h2 style="margin:0;font-size:15px">${esc(f.full_name)}</h2>
                <div class="small">${esc(f.location || 'Remote')}</div>
              </div>
            </div>
            ${badge(f.availability)}
          </div>
          <p class="small" style="color:var(--text-soft);margin-bottom:10px">${esc(shorten(f.bio, 120))}</p>
          <div class="chips">
            ${f.skills.map(s => `<span class="badge light">${esc(s)}</span>`).join('') || '<span class="small">No skills listed</span>'}
          </div>
        </div>
        <div style="display:flex;justify-content:space-between;align-items:center;padding-top:10px;border-top:1px solid var(--border)">
          <div>
            <strong class="mono">${money(f.hourly_rate)}</strong><span class="small">/hr</span>
            <span class="small"> &middot; ${esc(f.experience_years)} yrs</span>
          </div>
          <div class="small">Rating: <strong class="mono">${f.avg_rating !== null ? f.avg_rating + ' / 5' : 'Unrated'}</strong></div>
        </div>
      </div>`).join('') || '<div class="empty">No freelancers found</div>';
  }

  document.getElementById('search').addEventListener('input', draw);
  document.getElementById('avail').addEventListener('change', draw);
  draw();
});
