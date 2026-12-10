loadPage('projects.php', (projects, app, user) => {
  const statuses = [...new Set(projects.map(p => p.status))];
  const priorities = ['Low', 'Medium', 'High', 'Urgent'];
  const canPost = user.role === 'client' || user.role === 'admin';
  let onlyMine = false;

  app.innerHTML = `
    <div class="page-head">
      <div>
        <h1>AI Projects</h1>
        <p class="subtitle" id="count"></p>
      </div>
      <div style="display:flex;gap:8px;flex-wrap:wrap">
        ${user.role === 'client' ? '<button type="button" class="btn outline" id="mineToggle">My Projects Only</button>' : ''}
        ${canPost ? '<button type="button" class="btn" id="postBtn">Post Project</button>' : ''}
      </div>
    </div>
    <div class="filters">
      <input type="text" id="search" placeholder="Search project title or client...">
      <select id="status">
        <option value="">All Statuses</option>
        ${statuses.map(s => `<option value="${esc(s)}">${esc(s)}</option>`).join('')}
      </select>
      <select id="priority">
        <option value="">All Priorities</option>
        ${priorities.map(pr => `<option value="${esc(pr)}">${esc(pr)}</option>`).join('')}
      </select>
    </div>
    <div class="card" id="list"></div>`;

  function draw() {
    const q = document.getElementById('search').value.toLowerCase();
    const st = document.getElementById('status').value;
    const pr = document.getElementById('priority').value;
    const rows = projects.filter(p =>
      (!st || p.status === st) &&
      (!pr || p.priority === pr) &&
      (!onlyMine || Number(p.client_id) === Number(user.id)) &&
      (p.title + ' ' + p.organization_name).toLowerCase().includes(q));

    document.getElementById('count').textContent = `Showing ${rows.length} of ${projects.length} projects (budgets in LKR)`;
    document.getElementById('list').innerHTML = table(
      ['Project', 'Client', 'Budget Range', 'Deadline', 'Status', 'Priority'],
      rows.map(p => `
        <tr>
          <td>
            <a href="project.html?id=${p.project_id}"><strong>${esc(p.title)}</strong></a>
            <div class="small">${esc(shorten(p.description, 85))}</div>
          </td>
          <td>${esc(p.organization_name)}</td>
          <td class="num">${money(p.budget_min)} - ${money(p.budget_max)}</td>
          <td class="mono">${esc(p.deadline || '-')}</td>
          <td>${badge(p.status)}</td>
          <td>${badge(p.priority, 'light')}</td>
        </tr>`).join(''),
      [2]
    );
  }

  document.getElementById('search').addEventListener('input', draw);
  document.getElementById('status').addEventListener('change', draw);
  document.getElementById('priority').addEventListener('change', draw);

  const mineBtn = document.getElementById('mineToggle');
  if (mineBtn) {
    mineBtn.addEventListener('click', () => {
      onlyMine = !onlyMine;
      mineBtn.classList.toggle('outline', !onlyMine);
      mineBtn.textContent = onlyMine ? 'Showing My Projects' : 'My Projects Only';
      draw();
    });
  }

  const postBtn = document.getElementById('postBtn');
  if (postBtn) {
    postBtn.addEventListener('click', async () => {
      let skillsList = [];
      let clientsList = [];
      try {
        const sk = await api('skills.php');
        skillsList = sk.skills || [];
        if (user.role === 'admin') {
          clientsList = await api('clients.php');
        }
      } catch (err) {
        toast(err.message, true);
        return;
      }

      const modal = openModal({
        title: 'Publish New AI Project',
        bodyHtml: `
          <form id="postProjectForm">
            ${user.role === 'admin' ? `
              <div class="field">
                <label for="npClient">Client Organization</label>
                <select id="npClient">
                  ${clientsList.map(c => `<option value="${c.client_id}">${esc(c.organization_name)}</option>`).join('')}
                </select>
              </div>` : ''}
            <div class="field">
              <label for="npTitle">Project Title</label>
              <input type="text" id="npTitle" required placeholder="e.g. Demand Forecasting Pipeline">
            </div>
            <div class="field">
              <label for="npDesc">Scope &amp; Requirements</label>
              <textarea id="npDesc" rows="3" required placeholder="Describe goals, datasets, and expected deliverables"></textarea>
            </div>
            <div class="grid cols-2">
              <div class="field">
                <label for="npMin">Min Budget (LKR)</label>
                <input type="number" id="npMin" min="0" step="10000" value="900000">
              </div>
              <div class="field">
                <label for="npMax">Max Budget (LKR)</label>
                <input type="number" id="npMax" min="0" step="10000" value="1800000">
              </div>
            </div>
            <div class="grid cols-3">
              <div class="field">
                <label for="npDeadline">Deadline</label>
                <input type="date" id="npDeadline">
              </div>
              <div class="field">
                <label for="npPriority">Priority</label>
                <select id="npPriority">
                  <option value="Low">Low</option>
                  <option value="Medium" selected>Medium</option>
                  <option value="High">High</option>
                  <option value="Urgent">Urgent</option>
                </select>
              </div>
              <div class="field">
                <label for="npHours">Est. Hours</label>
                <input type="number" id="npHours" min="1" value="120">
              </div>
            </div>
            <div class="field">
              <label>Required AI Skills</label>
              <div class="skill-checks">
                ${skillsList.map(s => `<label><input type="checkbox" name="skillIds" value="${s.skill_id}"> ${esc(s.skill_name)}</label>`).join('')}
              </div>
            </div>
            <div id="npErr" class="alert error" style="display:none"></div>
            <div style="display:flex;justify-content:flex-end;gap:8px;margin-top:14px">
              <button type="button" class="btn outline" id="npCancel">Cancel</button>
              <button type="submit" class="btn" id="npSubmit">Publish Project</button>
            </div>
          </form>`,
      });

      modal.querySelector('#npCancel').addEventListener('click', closeModal);
      modal.querySelector('#postProjectForm').addEventListener('submit', async (e) => {
        e.preventDefault();
        const errBox = modal.querySelector('#npErr');
        errBox.style.display = 'none';
        const submitBtn = modal.querySelector('#npSubmit');
        submitBtn.disabled = true;
        submitBtn.textContent = 'Publishing...';

        const selectedSkills = [...modal.querySelectorAll('input[name="skillIds"]:checked')].map(el => Number(el.value));
        const body = {
          title: modal.querySelector('#npTitle').value.trim(),
          description: modal.querySelector('#npDesc').value.trim(),
          budget_min: modal.querySelector('#npMin').value,
          budget_max: modal.querySelector('#npMax').value,
          deadline: modal.querySelector('#npDeadline').value,
          priority: modal.querySelector('#npPriority').value,
          estimated_hours: modal.querySelector('#npHours').value,
          skill_ids: selectedSkills,
        };
        if (user.role === 'admin') {
          body.client_id = modal.querySelector('#npClient').value;
        }

        try {
          const res = await api('projects.php', { method: 'POST', body });
          closeModal();
          toast('Project published');
          location.href = 'project.html?id=' + encodeURIComponent(res.project_id);
        } catch (err) {
          errBox.textContent = err.message;
          errBox.style.display = 'block';
          submitBtn.disabled = false;
          submitBtn.textContent = 'Publish Project';
        }
      });
    });
  }

  draw();
});
