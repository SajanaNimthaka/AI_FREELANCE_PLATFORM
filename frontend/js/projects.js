loadPage('projects.php', (projects, app) => {
  const statuses = [...new Set(projects.map(p => p.status))];
  app.innerHTML = `
    <div class="page-head">
      <div><h1>AI Projects</h1><p class="subtitle" id="count"></p></div>
    </div>
    <div class="filters">
      <input type="text" id="search" placeholder="Search title or client…">
      <select id="status"><option value="">All statuses</option>
        ${statuses.map(s => `<option>${esc(s)}</option>`).join('')}</select>
    </div>
    <div class="card" id="list"></div>`;

  function draw() {
    const q = document.getElementById('search').value.toLowerCase();
    const st = document.getElementById('status').value;
    const rows = projects.filter(p =>
      (!st || p.status === st) &&
      (p.title + ' ' + p.organization_name).toLowerCase().includes(q));
    document.getElementById('count').textContent = `${rows.length} of ${projects.length} projects`;
    document.getElementById('list').innerHTML = table(
      ['Project', 'Client', 'Budget', 'Deadline', 'Status', 'Priority'],
      rows.map(p => `
        <tr>
          <td><a href="project.html?id=${p.project_id}"><strong>${esc(p.title)}</strong></a>
              <div class="small">${esc(shorten(p.description))}</div></td>
          <td>${esc(p.organization_name)}</td>
          <td class="num">${money(p.budget_min)} – ${money(p.budget_max)}</td>
          <td>${esc(p.deadline || '—')}</td>
          <td>${badge(p.status)}</td>
          <td>${badge(p.priority, 'light')}</td>
        </tr>`).join(''), [2]);
  }
  document.getElementById('search').addEventListener('input', draw);
  document.getElementById('status').addEventListener('change', draw);
  draw();
});
