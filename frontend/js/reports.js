loadPage('reports.php', (d, app) => {
  const tabs = {
    freelancers: () => table(
      ['Freelancer', 'Rate', 'Projects', 'Completed', 'Earnings', 'Rating', 'Availability'],
      d.freelancers.map(f => `<tr><td>${esc(f.full_name)}</td><td class="num">${money(f.hourly_rate)}</td>
        <td class="num">${f.total_projects}</td><td class="num">${f.completed_projects}</td>
        <td class="num">${money(f.total_earnings)}</td><td class="num">${f.avg_rating ?? '—'}</td>
        <td>${badge(f.availability)}</td></tr>`).join(''), [1, 2, 3, 4, 5]),
    clients: () => table(
      ['Client', 'Total', 'Open', 'Active', 'Completed', 'Spend'],
      d.clients.map(c => `<tr><td>${esc(c.organization_name)}</td><td class="num">${c.total_projects}</td>
        <td class="num">${c.open_projects}</td><td class="num">${c.active_projects}</td>
        <td class="num">${c.completed_projects}</td><td class="num">${money(c.total_spend)}</td></tr>`).join(''), [1, 2, 3, 4, 5]),
    payments: () => table(
      ['Project', 'Client', 'Freelancer', 'Agreed', 'Paid', 'Remaining', 'Status'],
      d.payments.map(p => `<tr><td>${esc(p.title)}</td><td>${esc(p.client)}</td><td>${esc(p.freelancer || '—')}</td>
        <td class="num">${money(p.agreed_amount)}</td><td class="num">${money(p.amount_paid)}</td>
        <td class="num">${money(p.amount_remaining)}</td><td>${badge(p.project_status)}</td></tr>`).join(''), [3, 4, 5]),
  };
  const labels = { freelancers: 'Freelancer Summary', clients: 'Client Summary', payments: 'Payment Summary' };

  app.innerHTML = `
    <div class="page-head"><div><h1>Reports &amp; Analytics</h1>
      <p class="subtitle">Built from the database views.</p></div></div>
    <div class="tabs">${Object.keys(tabs).map((k, i) =>
      `<button class="tab ${i ? '' : 'active'}" data-tab="${k}">${labels[k]}</button>`).join('')}</div>
    <div class="card" id="panel"></div>
    <p class="small" style="margin-top:16px">Views used: vw_freelancer_summary, vw_client_project_summary, vw_project_payment_summary, vw_skill_demand</p>`;

  const panel = document.getElementById('panel');
  panel.innerHTML = tabs.freelancers();
  app.querySelectorAll('.tab').forEach(btn => btn.addEventListener('click', () => {
    app.querySelectorAll('.tab').forEach(b => b.classList.remove('active'));
    btn.classList.add('active');
    panel.innerHTML = tabs[btn.dataset.tab]();
  }));
});
