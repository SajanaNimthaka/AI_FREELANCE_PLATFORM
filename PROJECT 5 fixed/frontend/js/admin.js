loadPage('admin.php', (d, app) => {
  let activeTab = 'clients';

  const pendingCount = d.payments.filter(p => p.status === 'Pending').length;
  const completedSum = d.payments.filter(p => p.status === 'Completed').reduce((a, p) => a + Number(p.amount || 0), 0);

  app.innerHTML = `
    <div class="page-head">
      <div>
        <h1>Admin Console</h1>
        <p class="subtitle">Manage user account statuses, settle LKR payments, and review platform staff.</p>
      </div>
      <button type="button" class="btn" id="recordPaymentBtn">Record LKR Payment</button>
    </div>

    <div class="grid cols-4" style="margin-bottom:18px">
      <div class="stat-card"><div class="label">Client Accounts</div><div class="value num">${d.clients.length}</div></div>
      <div class="stat-card"><div class="label">Freelancer Accounts</div><div class="value num">${d.freelancers.length}</div></div>
      <div class="stat-card"><div class="label">Pending Payments</div><div class="value num">${pendingCount}</div></div>
      <div class="stat-card highlight"><div class="label">Settled Volume</div><div class="value num">${money(completedSum)}</div></div>
    </div>

    <div class="tabs">
      <button type="button" class="tab active" data-tab="clients">Clients (${d.clients.length})</button>
      <button type="button" class="tab" data-tab="freelancers">Freelancers (${d.freelancers.length})</button>
      <button type="button" class="tab" data-tab="payments">Payments (${d.payments.length})</button>
      <button type="button" class="tab" data-tab="staff">Staff Directory (${d.admins.length})</button>
    </div>
    <div class="card" id="adminPanel"></div>`;

  const panel = document.getElementById('adminPanel');

  function renderTab() {
    if (activeTab === 'clients') {
      panel.innerHTML = table(
        ['Organization', 'Contact', 'Email', 'Industry', 'Status', 'Action'],
        d.clients.map(c => `
          <tr>
            <td><strong>${esc(c.organization_name)}</strong><div class="small">${esc(c.company_size)}</div></td>
            <td>${esc(c.contact_name)}</td>
            <td class="mono">${esc(c.email)}</td>
            <td>${esc(c.industry || '-')}</td>
            <td>${badge(c.status)}</td>
            <td>
              ${c.status === 'Active'
                ? `<button type="button" class="btn danger sm toggle-client" data-id="${c.client_id}" data-next="Suspended">Suspend</button>`
                : `<button type="button" class="btn outline sm toggle-client" data-id="${c.client_id}" data-next="Active">Activate</button>`}
            </td>
          </tr>`).join('')
      );
      panel.querySelectorAll('.toggle-client').forEach(btn => {
        btn.addEventListener('click', async () => {
          btn.disabled = true;
          try {
            await api('admin.php', {
              method: 'POST',
              body: { action: 'set_client_status', client_id: Number(btn.dataset.id), status: btn.dataset.next },
            });
            toast('Client status updated');
            location.reload();
          } catch (err) {
            toast(err.message, true);
            btn.disabled = false;
          }
        });
      });
    } else if (activeTab === 'freelancers') {
      panel.innerHTML = table(
        ['Freelancer', 'Email', 'Hourly Rate', 'Availability', 'Account Status', 'Action'],
        d.freelancers.map(f => `
          <tr>
            <td><strong>${esc(f.full_name)}</strong><div class="small">${esc(f.location || 'Remote')}</div></td>
            <td class="mono">${esc(f.email)}</td>
            <td class="num">${money(f.hourly_rate)}</td>
            <td>${badge(f.availability)}</td>
            <td>${badge(f.status)}</td>
            <td>
              ${f.status === 'Active'
                ? `<button type="button" class="btn danger sm toggle-fl" data-id="${f.freelancer_id}" data-next="Suspended">Suspend</button>`
                : `<button type="button" class="btn outline sm toggle-fl" data-id="${f.freelancer_id}" data-next="Active">Activate</button>`}
            </td>
          </tr>`).join(''),
        [2]
      );
      panel.querySelectorAll('.toggle-fl').forEach(btn => {
        btn.addEventListener('click', async () => {
          btn.disabled = true;
          try {
            await api('admin.php', {
              method: 'POST',
              body: { action: 'set_freelancer_status', freelancer_id: Number(btn.dataset.id), status: btn.dataset.next },
            });
            toast('Freelancer status updated');
            location.reload();
          } catch (err) {
            toast(err.message, true);
            btn.disabled = false;
          }
        });
      });
    } else if (activeTab === 'payments') {
      panel.innerHTML = table(
        ['Date', 'Project', 'Client / Freelancer', 'Method', 'Amount', 'Reference', 'Status', 'Action'],
        d.payments.map(p => `
          <tr>
            <td class="mono">${esc(String(p.payment_date).slice(0, 10))}</td>
            <td><strong>${esc(p.project_title)}</strong></td>
            <td class="small">${esc(p.client_name)} &rarr; ${esc(p.freelancer_name)}</td>
            <td>${esc(p.payment_method)}</td>
            <td class="num">${money(p.amount, 2)}</td>
            <td class="mono">${esc(p.transaction_ref || '-')}</td>
            <td>${badge(p.status)}</td>
            <td>
              ${p.status === 'Pending'
                ? `<button type="button" class="btn sm complete-pay" data-id="${p.payment_id}">Mark Completed</button>`
                : '<span class="small">-</span>'}
            </td>
          </tr>`).join(''),
        [4]
      );
      panel.querySelectorAll('.complete-pay').forEach(btn => {
        btn.addEventListener('click', async () => {
          btn.disabled = true;
          try {
            await api('admin.php', {
              method: 'POST',
              body: { action: 'complete_payment', payment_id: Number(btn.dataset.id) },
            });
            toast('Payment marked completed');
            location.reload();
          } catch (err) {
            toast(err.message, true);
            btn.disabled = false;
          }
        });
      });
    } else {
      panel.innerHTML = table(
        ['Name', 'Email', 'Staff Role', 'Status', 'Created'],
        d.admins.map(a => `
          <tr>
            <td><strong>${esc(a.full_name)}</strong></td>
            <td class="mono">${esc(a.email)}</td>
            <td><span class="badge light">${esc(a.role)}</span></td>
            <td>${badge(a.status)}</td>
            <td class="mono">${esc(String(a.created_at).slice(0, 10))}</td>
          </tr>`).join('')
      );
    }
  }

  app.querySelectorAll('.tab').forEach(btn => {
    btn.addEventListener('click', () => {
      app.querySelectorAll('.tab').forEach(b => b.classList.remove('active'));
      btn.classList.add('active');
      activeTab = btn.dataset.tab;
      renderTab();
    });
  });

  document.getElementById('recordPaymentBtn').addEventListener('click', () => {
    if (!d.active_assignments.length) {
      toast('No active assignments available for payment', true);
      return;
    }
    const modal = openModal({
      title: 'Record LKR Payment',
      bodyHtml: `
        <form id="payForm">
          <div class="field">
            <label for="payAssign">Active Assignment</label>
            <select id="payAssign">
              ${d.active_assignments.map(a => {
                const rem = Math.max(0, Number(a.agreed_amount) - Number(a.paid_amount));
                return `<option value="${a.assignment_id}" data-rem="${rem}">${esc(a.title)} (${esc(a.freelancer_name)} - Bal: ${money(rem)})</option>`;
              }).join('')}
            </select>
          </div>
          <div class="grid cols-2">
            <div class="field">
              <label for="payAmount">Amount (LKR)</label>
              <input type="number" id="payAmount" min="100" step="1000" required>
            </div>
            <div class="field">
              <label for="payMethod">Method</label>
              <select id="payMethod">
                <option value="Bank Transfer">Bank Transfer</option>
                <option value="PayPal">PayPal</option>
                <option value="Credit Card">Credit Card</option>
                <option value="Stripe">Stripe</option>
                <option value="Other">Other</option>
              </select>
            </div>
          </div>
          <div class="field">
            <label for="payRef">Transaction Reference</label>
            <input type="text" id="payRef" placeholder="e.g. TXN-LKR-204">
          </div>
          <div id="payErr" class="alert error" style="display:none"></div>
          <div style="display:flex;justify-content:flex-end;gap:8px">
            <button type="button" class="btn outline" id="payCancel">Cancel</button>
            <button type="submit" class="btn" id="paySave">Record Payment</button>
          </div>
        </form>`,
    });

    const assignSel = modal.querySelector('#payAssign');
    const amountInp = modal.querySelector('#payAmount');
    const syncRem = () => {
      const opt = assignSel.options[assignSel.selectedIndex];
      const rem = Number(opt ? opt.dataset.rem : 0);
      amountInp.value = rem > 0 ? rem : 100000;
    };
    assignSel.addEventListener('change', syncRem);
    syncRem();

    modal.querySelector('#payCancel').addEventListener('click', closeModal);
    modal.querySelector('#payForm').addEventListener('submit', async (e) => {
      e.preventDefault();
      const errBox = modal.querySelector('#payErr');
      errBox.style.display = 'none';
      const btn = modal.querySelector('#paySave');
      btn.disabled = true;
      try {
        await api('admin.php', {
          method: 'POST',
          body: {
            action: 'record_payment',
            assignment_id: Number(assignSel.value),
            amount: Number(amountInp.value),
            payment_method: modal.querySelector('#payMethod').value,
            transaction_ref: modal.querySelector('#payRef').value.trim(),
          },
        });
        closeModal();
        toast('Payment recorded');
        location.reload();
      } catch (err) {
        errBox.textContent = err.message;
        errBox.style.display = 'block';
        btn.disabled = false;
      }
    });
  });

  renderTab();
}, { roles: ['admin'] });
