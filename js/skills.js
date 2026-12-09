loadPage('skills.php', (d, app) => {
  const skillRows = d.skills.map(s => `
    <tr><td>${esc(s.skill_name)}</td><td>${esc(s.category)}</td>
    <td class="num">${s.projects_requiring}</td><td class="num">${s.freelancers_with_skill}</td></tr>`).join('');

  const services = d.services.map(s => `
    <div class="card">
      <h2 style="font-size:16px">${esc(s.service_name)}</h2>
      <p class="small">${esc(s.description)}</p>
      <div style="display:flex;justify-content:space-between">
        <strong style="color:var(--primary)">${money(s.base_price)}</strong>
        <span class="small">~${s.typical_duration_days} days</span>
      </div>
    </div>`).join('');

  app.innerHTML = `
    <div class="page-head"><div><h1>AI Skills &amp; Services</h1></div></div>
    <div class="grid" style="grid-template-columns: 2fr 3fr; align-items:start">
      <div class="card">
        <h2>Skill Demand</h2>
        ${table(['Skill', 'Category', 'Projects', 'Talent'], skillRows, [2, 3])}
      </div>
      <div>
        <h2>AI Services Catalogue</h2>
        <div class="grid cols-2">${services}</div>
      </div>
    </div>`;
});
