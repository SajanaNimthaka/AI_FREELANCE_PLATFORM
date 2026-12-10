loadPage('reports.php', (d, app) => {
  const totalEarnings = d.freelancers.reduce((a, f) => a + Number(f.total_earnings || 0), 0);
  const totalSpend = d.clients.reduce((a, c) => a + Number(c.total_spend || 0), 0);
  const totalAgreed = d.payments.reduce((a, p) => a + Number(p.agreed_amount || 0), 0);
  const totalPaid = d.payments.reduce((a, p) => a + Number(p.amount_paid || 0), 0);

  const tabs = {
    freelancers: () => `
      <div class="grid cols-3" style="margin-bottom:16px">
        <div class="stat-card"><div class="label">Total Freelancers</div><div class="value num">${d.freelancers.length}</div></div>
        <div class="stat-card"><div class="label">Completed Assignments</div><div class="value num">${d.freelancers.reduce((a, f) => a + Number(f.completed_projects || 0), 0)}</div></div>
        <div class="stat-card highlight"><div class="label">Total Paid Earnings</div><div class="value num">${money(totalEarnings)}</div></div>
      </div>
      ${table(
        ['Freelancer', 'Hourly Rate', 'Projects', 'Completed', 'Total Earnings', 'Avg Rating', 'Availability'],
        d.freelancers.map(f => `
          <tr>
            <td><strong>${esc(f.full_name)}</strong></td>
            <td class="num">${money(f.hourly_rate)}</td>
            <td class="num">${f.total_projects}</td>
            <td class="num">${f.completed_projects}</td>
            <td class="num">${money(f.total_earnings)}</td>
            <td class="num">${f.avg_rating ?? '-'}</td>
            <td>${badge(f.availability)}</td>
          </tr>`).join(''),
        [1, 2, 3, 4, 5]
      )}`,

    clients: () => `
      <div class="grid cols-3" style="margin-bottom:16px">
        <div class="stat-card"><div class="label">Total Clients</div><div class="value num">${d.clients.length}</div></div>
        <div class="stat-card"><div class="label">Total Projects Commissioned</div><div class="value num">${d.clients.reduce((a, c) => a + Number(c.total_projects || 0), 0)}</div></div>
        <div class="stat-card highlight"><div class="label">Total Committed Spend</div><div class="value num">${money(totalSpend)}</div></div>
      </div>
      ${table(
        ['Client', 'Total', 'Open', 'Active', 'Completed', 'Committed Spend'],
        d.clients.map(c => `
          <tr>
            <td><strong>${esc(c.organization_name)}</strong><div class="small">${esc(c.contact_name)}</div></td>
            <td class="num">${c.total_projects}</td>
            <td class="num">${c.open_projects}</td>
            <td class="num">${c.active_projects}</td>
            <td class="num">${c.completed_projects}</td>
            <td class="num">${money(c.total_spend)}</td>
          </tr>`).join(''),
        [1, 2, 3, 4, 5]
      )}`,

    payments: () => `
      <div class="grid cols-3" style="margin-bottom:16px">
        <div class="stat-card"><div class="label">Total Agreed Contracts</div><div class="value num">${money(totalAgreed)}</div></div>
        <div class="stat-card highlight"><div class="label">Total Paid</div><div class="value num">${money(totalPaid)}</div></div>
        <div class="stat-card"><div class="label">Outstanding Balance</div><div class="value num">${money(Math.max(0, totalAgreed - totalPaid))}</div></div>
      </div>
      ${table(
        ['Project', 'Client', 'Freelancer', 'Agreed', 'Paid', 'Remaining', 'Progress', 'Status'],
        d.payments.map(p => {
          const pct = Number(p.agreed_amount) > 0 ? Math.round((Number(p.amount_paid) / Number(p.agreed_amount)) * 100) : 0;
          return `
            <tr>
              <td><strong>${esc(p.title)}</strong></td>
              <td>${esc(p.client)}</td>
              <td>${esc(p.freelancer || '-')}</td>
              <td class="num">${money(p.agreed_amount)}</td>
              <td class="num">${money(p.amount_paid)}</td>
              <td class="num">${money(p.amount_remaining)}</td>
              <td style="min-width:90px">${meter(pct)}</td>
              <td>${badge(p.project_status)}</td>
            </tr>`;
        }).join(''),
        [3, 4, 5]
      )}`,
  };

  const labels = {
    freelancers: 'Freelancer Summary',
    clients: 'Client Summary',
    payments: 'Payment Summary',
  };

  app.innerHTML = `
    <div class="page-head">
      <div><h1>Reports &amp; Analytics</h1>
        <p class="subtitle">Generated directly from database reporting views in LKR.</p></div>
    </div>
    <div class="tabs">
      ${Object.keys(tabs).map((k, i) => `<button type="button" class="tab ${i ? '' : 'active'}" data-tab="${k}">${labels[k]}</button>`).join('')}
    </div>
    <div class="card" id="panel"></div>
    <p class="small" style="margin-top:14px">Source views: vw_freelancer_summary, vw_client_project_summary, vw_project_payment_summary</p>`;

  const panel = document.getElementById('panel');
  panel.innerHTML = tabs.freelancers();
  app.querySelectorAll('.tab').forEach(btn => btn.addEventListener('click', () => {
    app.querySelectorAll('.tab').forEach(b => b.classList.remove('active'));
    btn.classList.add('active');
    panel.innerHTML = tabs[btn.dataset.tab]();
  }));
}, { roles: ['admin'] });
