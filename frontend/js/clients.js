loadPage('clients.php', (list, app) => {
  app.innerHTML = `
    <div class="page-head"><div><h1>Clients</h1><p class="subtitle" id="count"></p></div></div>
    <div class="filters"><input type="text" id="search" placeholder="Search organization, contact or industry…"></div>
    <div class="card" id="list"></div>`;

  function draw() {
    const q = document.getElementById('search').value.toLowerCase();
    const rows = list.filter(c =>
      (c.organization_name + ' ' + c.contact_name + ' ' + (c.industry || '')).toLowerCase().includes(q));
    document.getElementById('count').textContent = `${rows.length} of ${list.length} clients`;
    document.getElementById('list').innerHTML = table(
      ['Organization', 'Industry', 'Size', 'Email', 'Projects', 'Status'],
      rows.map(c => `
        <tr>
          <td><strong>${esc(c.organization_name)}</strong><div class="small">${esc(c.contact_name)}</div></td>
          <td>${esc(c.industry || '—')}</td>
          <td>${esc(c.company_size)}</td>
          <td>${esc(c.email)}</td>
          <td>${badge(c.project_count, 'light')}</td>
          <td>${badge(c.status)}</td>
        </tr>`).join(''));
  }
  document.getElementById('search').addEventListener('input', draw);
  draw();
});
