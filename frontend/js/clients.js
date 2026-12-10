loadPage('clients.php', (list, app) => {
  const sizes = [...new Set(list.map(c => c.company_size))];

  app.innerHTML = `
    <div class="page-head">
      <div><h1>Clients</h1><p class="subtitle" id="count"></p></div>
      <a class="btn outline" href="admin.html">Manage Status in Admin Console</a>
    </div>
    <div class="filters">
      <input type="text" id="search" placeholder="Search organization, contact or industry...">
      <select id="sizeFilter">
        <option value="">All Company Sizes</option>
        ${sizes.map(s => `<option value="${esc(s)}">${esc(s)}</option>`).join('')}
      </select>
    </div>
    <div class="card" id="list"></div>`;

  function draw() {
    const q = document.getElementById('search').value.toLowerCase();
    const sz = document.getElementById('sizeFilter').value;
    const rows = list.filter(c =>
      (!sz || c.company_size === sz) &&
      (c.organization_name + ' ' + c.contact_name + ' ' + (c.industry || '')).toLowerCase().includes(q));
    document.getElementById('count').textContent = `${rows.length} of ${list.length} client organizations`;
    document.getElementById('list').innerHTML = table(
      ['Organization', 'Industry', 'Size', 'Email', 'Projects', 'Status'],
      rows.map(c => `
        <tr>
          <td><strong>${esc(c.organization_name)}</strong><div class="small">${esc(c.contact_name)}</div></td>
          <td>${esc(c.industry || '-')}</td>
          <td>${esc(c.company_size)}</td>
          <td class="mono">${esc(c.email)}</td>
          <td class="num">${badge(c.project_count, 'light')}</td>
          <td>${badge(c.status)}</td>
        </tr>`).join(''),
      [4]
    );
  }

  document.getElementById('search').addEventListener('input', draw);
  document.getElementById('sizeFilter').addEventListener('change', draw);
  draw();
}, { roles: ['admin'] });
