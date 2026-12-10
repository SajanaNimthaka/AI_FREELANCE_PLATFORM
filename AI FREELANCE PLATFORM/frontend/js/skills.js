loadPage('skills.php', (d, app, user) => {
  const isAdmin = user.role === 'admin';
  const maxReq = Math.max(1, ...d.skills.map(s => Number(s.projects_requiring) || 0));

  const skillRows = d.skills.map(s => {
    const pct = Math.round(((Number(s.projects_requiring) || 0) / maxReq) * 100);
    return `
      <tr>
        <td>
          <strong>${esc(s.skill_name)}</strong>
          <div style="margin-top:5px">${meter(pct)}</div>
        </td>
        <td><span class="badge light">${esc(s.category)}</span></td>
        <td class="num">${s.projects_requiring}</td>
        <td class="num">${s.freelancers_with_skill}</td>
      </tr>`;
  }).join('');

  const services = d.services.map(s => `
    <div class="card" style="display:flex;flex-direction:column;justify-content:space-between;gap:12px">
      <div>
        <h2 style="font-size:15px;margin-bottom:6px">${esc(s.service_name)}</h2>
        <p class="small" style="margin:0;color:var(--text-soft)">${esc(s.description)}</p>
      </div>
      <div style="display:flex;justify-content:space-between;align-items:center;padding-top:10px;border-top:1px solid var(--border)">
        <strong class="mono" style="color:var(--accent)">${money(s.base_price)}</strong>
        <span class="small">~${s.typical_duration_days} days</span>
      </div>
    </div>`).join('');

  app.innerHTML = `
    <div class="page-head">
      <div><h1>AI Skills &amp; Services</h1><p class="subtitle">Market demand by skill and standardized service base rates in LKR.</p></div>
      ${isAdmin ? `
        <div style="display:flex;gap:8px;flex-wrap:wrap">
          <button type="button" class="btn outline" id="addSkillBtn">Add Skill</button>
          <button type="button" class="btn" id="addServiceBtn">Add Service</button>
        </div>` : ''}
    </div>
    <div class="grid split-skills">
      <div class="card">
        <h2>Skill Demand</h2>
        ${table(['Skill', 'Category', 'Projects', 'Talent'], skillRows, [2, 3])}
      </div>
      <div>
        <h2 style="margin-bottom:12px">AI Services Catalogue</h2>
        <div class="grid cols-2">${services}</div>
      </div>
    </div>`;

  if (isAdmin) {
    document.getElementById('addSkillBtn').addEventListener('click', () => {
      const m = openModal({
        title: 'Add AI Skill',
        bodyHtml: `
          <form id="skForm">
            <div class="field"><label>Skill Name</label><input type="text" id="skName" required></div>
            <div class="field"><label>Category</label><input type="text" id="skCat" required placeholder="e.g. Machine Learning, NLP"></div>
            <div class="field"><label>Description</label><textarea id="skDesc" rows="2"></textarea></div>
            <div id="skErr" class="alert error" style="display:none"></div>
            <div style="display:flex;justify-content:flex-end;gap:8px">
              <button type="button" class="btn outline" id="skCancel">Cancel</button>
              <button type="submit" class="btn">Save Skill</button>
            </div>
          </form>`,
      });
      m.querySelector('#skCancel').addEventListener('click', closeModal);
      m.querySelector('#skForm').addEventListener('submit', async (e) => {
        e.preventDefault();
        try {
          await api('skills.php', {
            method: 'POST',
            body: {
              type: 'skill',
              skill_name: m.querySelector('#skName').value.trim(),
              category: m.querySelector('#skCat').value.trim(),
              description: m.querySelector('#skDesc').value.trim(),
            },
          });
          closeModal();
          toast('Skill added');
          location.reload();
        } catch (err) {
          m.querySelector('#skErr').textContent = err.message;
          m.querySelector('#skErr').style.display = 'block';
        }
      });
    });

    document.getElementById('addServiceBtn').addEventListener('click', () => {
      const m = openModal({
        title: 'Add AI Service Package',
        bodyHtml: `
          <form id="svForm">
            <div class="field"><label>Service Name</label><input type="text" id="svName" required></div>
            <div class="field"><label>Description</label><textarea id="svDesc" rows="2"></textarea></div>
            <div class="grid cols-2">
              <div class="field"><label>Base Price (LKR)</label><input type="number" id="svPrice" min="1000" step="10000" value="900000" required></div>
              <div class="field"><label>Typical Duration (Days)</label><input type="number" id="svDays" min="1" value="21" required></div>
            </div>
            <div id="svErr" class="alert error" style="display:none"></div>
            <div style="display:flex;justify-content:flex-end;gap:8px">
              <button type="button" class="btn outline" id="svCancel">Cancel</button>
              <button type="submit" class="btn">Save Service</button>
            </div>
          </form>`,
      });
      m.querySelector('#svCancel').addEventListener('click', closeModal);
      m.querySelector('#svForm').addEventListener('submit', async (e) => {
        e.preventDefault();
        try {
          await api('skills.php', {
            method: 'POST',
            body: {
              type: 'service',
              service_name: m.querySelector('#svName').value.trim(),
              description: m.querySelector('#svDesc').value.trim(),
              base_price: m.querySelector('#svPrice').value,
              typical_duration_days: m.querySelector('#svDays').value,
            },
          });
          closeModal();
          toast('Service added');
          location.reload();
        } catch (err) {
          m.querySelector('#svErr').textContent = err.message;
          m.querySelector('#svErr').style.display = 'block';
        }
      });
    });
  }
});
