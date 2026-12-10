const projectId = new URLSearchParams(location.search).get('id') || 0;

loadPage('project.php?id=' + encodeURIComponent(projectId), (d, app, user) => {
  const p = d.project;
  const a = d.assignment;
  const perm = d.permissions || {};
  document.title = p.title + ' - AI Freelance Hub';

  const skills = d.skills.map(s => `<span class="badge light">${esc(s.skill_name)} (${esc(s.importance)})</span>`).join('')
    || '<span class="small">None specified</span>';

  const proposalsHtml = d.proposals.map(pr => {
    const canAcceptThis = perm.can_accept_proposal && ['Submitted', 'Under Review'].includes(pr.status);
    return `
      <tr>
        <td>
          <strong>${esc(pr.full_name)}</strong>
          <div class="small">${esc(pr.location || 'Remote')} &middot; <span class="mono">${money(pr.hourly_rate)}/hr</span></div>
        </td>
        <td class="num">${money(pr.proposed_amount)}</td>
        <td class="mono">${pr.estimated_days} days</td>
        <td>${badge(pr.status)}</td>
        <td class="small">${esc(shorten(pr.cover_letter, 110))}</td>
        ${perm.can_accept_proposal ? `<td>${canAcceptThis ? `<button type="button" class="btn sm accept-btn" data-id="${pr.proposal_id}">Accept &amp; Assign</button>` : '<span class="small">-</span>'}</td>` : ''}
      </tr>`;
  }).join('');

  let assignmentHtml = '';
  if (a) {
    const totalPaid = d.payments
      .filter(x => x.status === 'Completed')
      .reduce((acc, x) => acc + Number(x.amount || 0), 0);
    const pct = a.agreed_amount > 0 ? Math.round((totalPaid / Number(a.agreed_amount)) * 100) : 0;

    const pays = d.payments.map(x => `
      <tr>
        <td class="mono">${esc(String(x.payment_date).slice(0, 10))}</td>
        <td class="num">${money(x.amount, 2)}</td>
        <td>${esc(x.payment_method)}</td>
        <td>${badge(x.status)}</td>
        <td class="mono">${esc(x.transaction_ref || '-')}</td>
      </tr>`).join('');

    assignmentHtml = `
      <div class="card kv">
        <div class="card-head">
          <h2>Active Assignment &amp; LKR Settlement</h2>
          ${badge(a.status)}
        </div>
        <div class="grid cols-3" style="margin-bottom:14px">
          <div><div class="small">Assigned Freelancer</div><strong>${esc(a.full_name)}</strong></div>
          <div><div class="small">Agreed Amount</div><strong class="mono">${money(a.agreed_amount, 2)}</strong></div>
          <div><div class="small">Timeline</div><span class="mono">${esc(a.start_date || '-')} to ${esc(a.expected_end_date || '-')}</span></div>
        </div>
        <div style="margin-bottom:16px">
          <div style="display:flex;justify-content:space-between;font-size:12px;margin-bottom:5px">
            <span class="small">Completed Payments: <strong class="mono">${money(totalPaid, 2)}</strong></span>
            <span class="mono">${Math.min(100, pct)}%</span>
          </div>
          ${meter(pct)}
        </div>
        ${table(['Date', 'Amount', 'Method', 'Status', 'Reference'], pays, [1])}
      </div>`;
  }

  const statuses = ['Open', 'Under Review', 'Assigned', 'In Progress', 'Completed', 'Cancelled'];
  const statusControl = perm.can_update_status ? `
    <div style="display:flex;gap:6px;align-items:center;margin-top:10px;justify-content:flex-end">
      <select id="statusSelect" aria-label="Project status">
        ${statuses.map(st => `<option value="${st}" ${st === p.status ? 'selected' : ''}>${st}</option>`).join('')}
      </select>
      <button type="button" class="btn outline sm" id="saveStatusBtn">Update Status</button>
    </div>` : '';

  const propHeaders = ['Freelancer', 'Proposed Amount', 'Est. Days', 'Status', 'Cover Letter'];
  const propNumCols = [1];
  if (perm.can_accept_proposal) propHeaders.push('Action');

  app.innerHTML = `
    <div class="breadcrumb"><a href="projects.html">Projects</a> / ${esc(p.title)}</div>
    <div class="page-head">
      <div>
        <h1>${esc(p.title)}</h1>
        <p class="subtitle" style="margin-bottom:8px">Client: <strong>${esc(p.organization_name)}</strong> (${esc(p.contact_name)})</p>
        <div style="display:flex;gap:8px;align-items:center;flex-wrap:wrap">
          ${badge(p.status)} ${badge(p.priority, 'light')}
          ${p.estimated_hours ? `<span class="small">Est. ${p.estimated_hours} hrs</span>` : ''}
        </div>
      </div>
      <div style="text-align:right">
        <div class="price mono">${money(p.budget_min)} - ${money(p.budget_max)}</div>
        <div class="small">Deadline: <span class="mono">${esc(p.deadline || 'Flexible')}</span></div>
        ${statusControl}
      </div>
    </div>

    <div class="card">
      <h2>Project Brief</h2>
      <p>${esc(p.description)}</p>
      <h3 style="margin-top:16px">Required Skills</h3>
      <div class="chips">${skills}</div>
    </div>

    ${assignmentHtml}

    <div class="card">
      <div class="card-head">
        <h2>Proposals (${d.proposals.length})</h2>
        ${perm.can_submit_proposal ? '<button type="button" class="btn sm" id="submitPropBtn">Submit Proposal</button>' : ''}
        ${perm.already_proposed ? '<span class="badge light">You already submitted a proposal</span>' : ''}
      </div>
      ${table(propHeaders, proposalsHtml, propNumCols)}
    </div>`;

  const saveStatusBtn = document.getElementById('saveStatusBtn');
  if (saveStatusBtn) {
    saveStatusBtn.addEventListener('click', async () => {
      const nextStatus = document.getElementById('statusSelect').value;
      saveStatusBtn.disabled = true;
      try {
        await api('project.php', {
          method: 'POST',
          body: { action: 'update_status', project_id: p.project_id, status: nextStatus },
        });
        toast('Project status updated');
        location.reload();
      } catch (err) {
        toast(err.message, true);
        saveStatusBtn.disabled = false;
      }
    });
  }

  document.querySelectorAll('.accept-btn').forEach(btn => {
    btn.addEventListener('click', async () => {
      if (!confirm('Accept this proposal and assign the freelancer to the project?')) return;
      btn.disabled = true;
      try {
        await api('project.php', {
          method: 'POST',
          body: { action: 'accept_proposal', proposal_id: Number(btn.dataset.id) },
        });
        toast('Freelancer assigned to project');
        location.reload();
      } catch (err) {
        toast(err.message, true);
        btn.disabled = false;
      }
    });
  });

  const submitPropBtn = document.getElementById('submitPropBtn');
  if (submitPropBtn) {
    submitPropBtn.addEventListener('click', () => {
      const defaultBid = p.budget_min || 1000000;
      const modal = openModal({
        title: 'Submit Freelancer Proposal',
        bodyHtml: `
          <form id="propForm">
            <div class="grid cols-2">
              <div class="field">
                <label for="prAmount">Proposed Amount (LKR)</label>
                <input type="number" id="prAmount" min="1000" step="5000" value="${Number(defaultBid)}" required>
              </div>
              <div class="field">
                <label for="prDays">Estimated Delivery (Days)</label>
                <input type="number" id="prDays" min="1" value="21" required>
              </div>
            </div>
            <div class="field">
              <label for="prCover">Cover Letter &amp; Technical Approach</label>
              <textarea id="prCover" rows="4" required placeholder="Outline your architecture, milestones, and relevant experience"></textarea>
            </div>
            <div id="prErr" class="alert error" style="display:none"></div>
            <div style="display:flex;justify-content:flex-end;gap:8px">
              <button type="button" class="btn outline" id="prCancel">Cancel</button>
              <button type="submit" class="btn" id="prSubmit">Submit Proposal</button>
            </div>
          </form>`,
      });
      modal.querySelector('#prCancel').addEventListener('click', closeModal);
      modal.querySelector('#propForm').addEventListener('submit', async (e) => {
        e.preventDefault();
        const errBox = modal.querySelector('#prErr');
        errBox.style.display = 'none';
        const btn = modal.querySelector('#prSubmit');
        btn.disabled = true;
        try {
          await api('project.php', {
            method: 'POST',
            body: {
              action: 'submit_proposal',
              project_id: p.project_id,
              proposed_amount: modal.querySelector('#prAmount').value,
              estimated_days: modal.querySelector('#prDays').value,
              cover_letter: modal.querySelector('#prCover').value.trim(),
            },
          });
          closeModal();
          toast('Proposal submitted');
          location.reload();
        } catch (err) {
          errBox.textContent = err.message;
          errBox.style.display = 'block';
          btn.disabled = false;
        }
      });
    });
  }
});
