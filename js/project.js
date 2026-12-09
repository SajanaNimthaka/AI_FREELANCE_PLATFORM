const projectId = new URLSearchParams(location.search).get('id') || 0;
loadPage('project.php?id=' + encodeURIComponent(projectId), (d, app) => {
  const p = d.project, a = d.assignment;
  document.title = p.title + ' – AI Freelance Hub';

  const skills = d.skills.map(s => `<span class="badge light">${esc(s.skill_name)} (${esc(s.importance)})</span>`).join('')
    || '<span class="small">None specified</span>';

  const proposals = d.proposals.map(pr => `
    <tr>
      <td>${esc(pr.full_name)}<div class="small">${esc(pr.location)} · ${money(pr.hourly_rate)}/hr</div></td>
      <td class="num">${money(pr.proposed_amount)}</td>
      <td>${pr.estimated_days} days</td>
      <td>${badge(pr.status)}</td>
      <td class="small">${esc(shorten(pr.cover_letter, 100))}</td>
    </tr>`).join('');

  let assignment = '';
  if (a) {
    const pays = d.payments.map(x => `
      <tr><td>${esc(String(x.payment_date).slice(0, 10))}</td><td class="num">${money(x.amount, 2)}</td>
      <td>${esc(x.payment_method)}</td><td>${badge(x.status)}</td><td>${esc(x.transaction_ref || '—')}</td></tr>`).join('');
    assignment = `
      <div class="card kv">
        <h2>Current Assignment</h2>
        <p><strong>Freelancer:</strong> ${esc(a.full_name)}</p>
        <p><strong>Agreed amount:</strong> ${money(a.agreed_amount, 2)}</p>
        <p><strong>Period:</strong> ${esc(a.start_date || '—')} → ${esc(a.expected_end_date || '—')}</p>
        <p><strong>Status:</strong> ${badge(a.status)}</p>
        <h2 style="margin-top:16px">Payments</h2>
        ${table(['Date', 'Amount', 'Method', 'Status', 'Reference'], pays, [1])}
      </div>`;
  }

  app.innerHTML = `
    <div class="breadcrumb"><a href="projects.html">Projects</a> / ${esc(p.title)}</div>
    <div class="page-head">
      <div>
        <h1>${esc(p.title)}</h1>
        <p class="subtitle" style="margin-bottom:8px">Client: <strong>${esc(p.organization_name)}</strong> (${esc(p.contact_name)})</p>
        ${badge(p.status)} ${badge(p.priority, 'light')}
      </div>
      <div style="text-align:right">
        <div class="price">${money(p.budget_min)} – ${money(p.budget_max)}</div>
        <div class="small">Deadline: ${esc(p.deadline || 'Flexible')}</div>
      </div>
    </div>
    <div class="card">
      <h2>Description</h2>
      <p>${esc(p.description)}</p>
      <h2>Required Skills</h2>
      <div class="chips">${skills}</div>
    </div>
    ${assignment}
    <div class="card">
      <h2>Proposals (${d.proposals.length})</h2>
      ${table(['Freelancer', 'Amount', 'Est. Days', 'Status', 'Cover Letter'], proposals, [1])}
    </div>`;
});
