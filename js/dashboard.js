loadPage('stats.php', (d, app) => {
  const s = d.stats;
  const stat = (label, value) => `<div class="card stat"><div class="label">${label}</div><div class="value">${value}</div></div>`;

  const recent = d.recent_projects.map(p => `
    <tr>
      <td><a href="project.html?id=${p.project_id}">${esc(p.title)}</a></td>
      <td>${esc(p.organization_name)}</td>
      <td class="num">${money(p.budget_max)}</td>
      <td>${badge(p.status)}</td>
    </tr>`).join('');

  const skills = d.top_skills.map(k => `
    <tr><td>${esc(k.skill_name)}</td><td class="num">${k.projects_requiring}</td><td class="num">${k.freelancers_with_skill}</td></tr>`).join('');

  app.innerHTML = `
    <div class="card intro">
      <h1>AI Projects &amp; Services Freelancing Platform</h1>
      <p>Connect clients with AI freelancers — Machine Learning, NLP, Computer Vision, Generative AI and more.</p>
    </div>
    <div class="grid cols-6" style="margin-bottom:20px">
      ${stat('Projects', s.projects)}
      ${stat('Open', s.open)}
      ${stat('Freelancers', s.freelancers)}
      ${stat('Clients', s.clients)}
      ${stat('Proposals', s.proposals)}
      ${stat('Revenue', money(s.revenue))}
    </div>
    <div class="grid" style="grid-template-columns: 3fr 2fr">
      <div class="card">
        <h2>Recent Projects</h2>
        ${table(['Title', 'Client', 'Budget', 'Status'], recent, [2])}
        <p><a class="btn outline" href="projects.html">View all projects</a></p>
      </div>
      <div class="card">
        <h2>Top In-Demand Skills</h2>
        ${table(['Skill', 'Projects', 'Talent'], skills, [1, 2])}
        <p><a class="btn outline" href="skills.html">All skills</a></p>
      </div>
    </div>`;
});
