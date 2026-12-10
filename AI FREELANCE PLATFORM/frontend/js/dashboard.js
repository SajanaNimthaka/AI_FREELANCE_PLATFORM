loadPage('stats.php', (d, app, user) => {
  const s = d.stats;
  const us = d.user_summary || {};
  const stat = (label, value, highlight = false) =>
    `<div class="stat-card ${highlight ? 'highlight' : ''}">
       <div class="label">${label}</div>
       <div class="value num">${value}</div>
     </div>`;

  let roleLine = '';
  let ctaHtml = '';
  if (user.role === 'client') {
    roleLine = `Your organization (${user.organization || user.name}) has ${us.my_projects ?? 0} total projects (${us.my_open_projects ?? 0} open).`;
    ctaHtml = `<a class="btn" href="projects.html">Post New Project</a>`;
  } else if (user.role === 'freelancer') {
    roleLine = `You have ${us.my_proposals ?? 0} submitted proposals and ${us.my_assignments ?? 0} active assignments.`;
    ctaHtml = `<a class="btn" href="projects.html">Browse Open Projects</a>`;
  } else {
    roleLine = `Administrator overview: ${us.pending_payments ?? 0} pending LKR payments and ${us.admin_accounts ?? 0} active staff accounts.`;
    ctaHtml = `<a class="btn" href="admin.html">Open Admin Console</a>`;
  }

  const maxDemand = Math.max(1, ...d.top_skills.map(k => Number(k.projects_requiring) || 0));

  const recent = d.recent_projects.map(p => `
    <tr>
      <td><a href="project.html?id=${p.project_id}"><strong>${esc(p.title)}</strong></a></td>
      <td>${esc(p.organization_name)}</td>
      <td class="num">${money(p.budget_max)}</td>
      <td>${badge(p.status)}</td>
    </tr>`).join('');

  const skills = d.top_skills.map(k => {
    const pct = Math.round(((Number(k.projects_requiring) || 0) / maxDemand) * 100);
    return `
      <tr>
        <td>
          <strong>${esc(k.skill_name)}</strong>
          <div style="margin-top:5px">${meter(pct)}</div>
        </td>
        <td class="num">${k.projects_requiring}</td>
        <td class="num">${k.freelancers_with_skill}</td>
      </tr>`;
  }).join('');

  app.innerHTML = `
    <div class="summary-banner">
      <div>
        <h1>Welcome back, ${esc(user.name)}</h1>
        <p class="subtitle">${esc(roleLine)}</p>
      </div>
      <div>${ctaHtml}</div>
    </div>

    <div class="grid cols-6" style="margin-bottom:20px">
      ${stat('Total Projects', s.projects)}
      ${stat('Open Briefs', s.open)}
      ${stat('Active Talent', s.freelancers)}
      ${stat('Active Clients', s.clients)}
      ${stat('Proposals', s.proposals)}
      ${stat('Settled Revenue', money(s.revenue), true)}
    </div>

    <div class="grid split-main">
      <div class="card">
        <div class="card-head">
          <h2>Recent AI Projects</h2>
          <a class="btn outline sm" href="projects.html">View All</a>
        </div>
        ${table(['Project', 'Client', 'Max Budget', 'Status'], recent, [2])}
      </div>
      <div class="card">
        <div class="card-head">
          <h2>Top In-Demand Skills</h2>
          <a class="btn outline sm" href="skills.html">Explore Skills</a>
        </div>
        ${table(['Skill', 'Projects', 'Talent'], skills, [1, 2])}
      </div>
    </div>`;
});
