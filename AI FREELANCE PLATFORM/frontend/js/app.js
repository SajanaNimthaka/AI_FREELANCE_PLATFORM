const API = '../backend/api/';

const ICONS = {
  dashboard: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75"><rect x="3" y="3" width="7" height="9" rx="1"/><rect x="14" y="3" width="7" height="5" rx="1"/><rect x="14" y="12" width="7" height="9" rx="1"/><rect x="3" y="16" width="7" height="5" rx="1"/></svg>',
  projects: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75"><path d="M3 7a2 2 0 0 1 2-2h4l2 2h8a2 2 0 0 1 2 2v8a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2z"/></svg>',
  freelancers: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75"><path d="M16 21v-2a4 4 0 0 0-4-4H6a4 4 0 0 0-4 4v2"/><circle cx="9" cy="7" r="4"/><path d="M22 21v-2a4 4 0 0 0-3-3.87"/><path d="M16 3.13a4 4 0 0 1 0 7.75"/></svg>',
  clients: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75"><path d="M3 21h18"/><path d="M5 21V7l8-4v18"/><path d="M19 21V11l-6-4"/><path d="M9 9v.01"/><path d="M9 12v.01"/><path d="M9 15v.01"/><path d="M9 18v.01"/></svg>',
  skills: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75"><polygon points="12 2 2 7 12 12 22 7 12 2"/><polyline points="2 17 12 22 22 17"/><polyline points="2 12 12 17 22 12"/></svg>',
  reports: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75"><line x1="18" y1="20" x2="18" y2="10"/><line x1="12" y1="20" x2="12" y2="4"/><line x1="6" y1="20" x2="6" y2="14"/></svg>',
  admin: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75"><path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10z"/></svg>',
  menu: '<svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><line x1="3" y1="6" x2="21" y2="6"/><line x1="3" y1="12" x2="21" y2="12"/><line x1="3" y1="18" x2="21" y2="18"/></svg>',
};

const NAV_ITEMS = [
  { href: 'index.html',       label: 'Dashboard',         key: 'dashboard',   roles: ['admin', 'client', 'freelancer'], section: 'workspace' },
  { href: 'projects.html',    label: 'Projects',          key: 'projects',    roles: ['admin', 'client', 'freelancer'], section: 'workspace' },
  { href: 'freelancers.html', label: 'Freelancers',       key: 'freelancers', roles: ['admin', 'client', 'freelancer'], section: 'workspace' },
  { href: 'skills.html',      label: 'Skills & Services', key: 'skills',      roles: ['admin', 'client', 'freelancer'], section: 'workspace' },
  { href: 'clients.html',     label: 'Clients',           key: 'clients',     roles: ['admin'], section: 'admin' },
  { href: 'reports.html',     label: 'Reports',           key: 'reports',     roles: ['admin'], section: 'admin' },
  { href: 'admin.html',       label: 'Admin Console',     key: 'admin',       roles: ['admin'], section: 'admin' },
];

const PAGE_TITLES = {
  dashboard: 'Dashboard',
  projects: 'Projects',
  project: 'Project Details',
  freelancers: 'Freelancer Directory',
  clients: 'Client Accounts',
  skills: 'Skills & Services',
  reports: 'Analytics & Reports',
  admin: 'Admin Console',
};

let currentUser = null;

function initials(name) {
  const parts = String(name || 'U').trim().split(/\s+/);
  return parts.slice(0, 2).map(p => p[0] ? p[0].toUpperCase() : '').join('') || 'U';
}

function renderShell(user) {
  if (document.querySelector('.app-shell')) return;
  const current = document.body.dataset.page || 'dashboard';
  const appEl = document.getElementById('app');

  const workspaceLinks = NAV_ITEMS.filter(n => n.section === 'workspace' && n.roles.includes(user.role));
  const adminLinks = NAV_ITEMS.filter(n => n.section === 'admin' && n.roles.includes(user.role));

  const renderLink = n => {
    const active = (n.key === current || (current === 'project' && n.key === 'projects')) ? 'active' : '';
    return `<a href="${n.href}" class="nav-item ${active}">${ICONS[n.key] || ''}<span>${n.label}</span></a>`;
  };

  const navHtml = `
    <div class="nav-section">Workspace</div>
    ${workspaceLinks.map(renderLink).join('')}
    ${adminLinks.length ? `<div class="nav-section">Administration</div>${adminLinks.map(renderLink).join('')}` : ''}
  `;

  const roleText = user.role === 'admin'
    ? (user.sub_role || 'Admin')
    : (user.role === 'client' ? `Client${user.organization ? ' - ' + user.organization : ''}` : 'Freelancer');

  const shell = document.createElement('div');
  shell.className = 'app-shell';
  shell.innerHTML = `
    <div class="drawer-backdrop" id="drawerBackdrop"></div>
    <aside class="sidebar" id="sidebar">
      <a class="sidebar-brand" href="index.html" style="text-decoration:none">
        <span class="brand-mark">AF</span>
        <div>
          <div class="brand-title">AI Freelance Hub</div>
          <div class="brand-sub">LKR Operations Portal</div>
        </div>
      </a>
      <nav class="sidebar-nav">${navHtml}</nav>
      <div class="sidebar-footer">Currency: LKR</div>
    </aside>
    <div class="main-wrap">
      <header class="topbar">
        <div class="topbar-left">
          <button type="button" class="menu-toggle" id="menuToggle" aria-label="Menu">${ICONS.menu}</button>
          <span class="topbar-title">${esc(PAGE_TITLES[current] || 'Portal')}</span>
        </div>
        <div class="topbar-right">
          <span class="currency-pill">LKR</span>
          <div class="user-chip">
            <span class="avatar teal">${esc(initials(user.name))}</span>
            <div class="user-meta">
              <div class="user-name">${esc(user.name)}</div>
              <div class="user-role">${esc(roleText)}</div>
            </div>
          </div>
          <button type="button" class="btn outline sm" id="logoutBtn">Sign Out</button>
        </div>
      </header>
      <main class="content" id="contentHost"></main>
      <footer class="site-footer">
        <span>AI Projects &amp; Services Freelancing Platform</span>
        <span>All amounts displayed in Sri Lankan Rupees (LKR)</span>
      </footer>
    </div>`;

  appEl.replaceWith(shell);
  document.getElementById('contentHost').appendChild(appEl);

  const sidebar = document.getElementById('sidebar');
  const backdrop = document.getElementById('drawerBackdrop');
  const toggleMenu = () => {
    sidebar.classList.toggle('open');
    backdrop.classList.toggle('open');
  };
  document.getElementById('menuToggle').addEventListener('click', toggleMenu);
  backdrop.addEventListener('click', toggleMenu);

  document.getElementById('logoutBtn').addEventListener('click', async () => {
    await fetch(API + 'auth.php?action=logout', { method: 'POST', credentials: 'same-origin' }).catch(() => {});
    location.replace('login.html');
  });
}

async function api(endpoint, options = {}) {
  const fetchOpts = {
    method: options.method || (options.body ? 'POST' : 'GET'),
    credentials: 'same-origin',
    headers: { ...(options.headers || {}) },
  };
  if (options.body !== undefined) {
    fetchOpts.headers['Content-Type'] = 'application/json';
    fetchOpts.body = typeof options.body === 'string' ? options.body : JSON.stringify(options.body);
  }
  const res = await fetch(API + endpoint, fetchOpts);
  const data = await res.json().catch(() => ({ error: 'Invalid response from server' }));
  if (res.status === 401 && !options.skipAuthRedirect) {
    location.replace('login.html');
    throw new Error('Session expired');
  }
  if (!res.ok || data.error) throw new Error(data.error || 'Request failed');
  return data;
}

function esc(v) {
  return String(v ?? '').replace(/[&<>"']/g, c =>
    ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]));
}

function money(v, decimals = 0) {
  return 'LKR ' + Number(v || 0).toLocaleString('en-LK',
    { minimumFractionDigits: decimals, maximumFractionDigits: decimals });
}

function badge(text, extra = '') {
  const cls = String(text ?? '').toLowerCase().replace(/\s+/g, '-');
  return `<span class="badge ${cls} ${extra}">${esc(text)}</span>`;
}

function shorten(text, n = 90) {
  text = String(text ?? '');
  return text.length > n ? text.slice(0, n) + '...' : text;
}

function meter(pct) {
  const clamped = Math.max(0, Math.min(100, Number(pct) || 0));
  return `<div class="meter"><div class="meter-fill" style="width:${clamped}%"></div></div>`;
}

function table(headers, rowsHtml, numCols = []) {
  const head = headers.map((h, i) => `<th class="${numCols.includes(i) ? 'num' : ''}">${h}</th>`).join('');
  const body = rowsHtml || `<tr><td class="empty" colspan="${headers.length}">No records found</td></tr>`;
  return `<div class="table-wrap"><table><thead><tr>${head}</tr></thead><tbody>${body}</tbody></table></div>`;
}

function toast(msg, isError = false) {
  let wrap = document.querySelector('.toast-wrap');
  if (!wrap) {
    wrap = document.createElement('div');
    wrap.className = 'toast-wrap';
    document.body.appendChild(wrap);
  }
  const item = document.createElement('div');
  item.className = 'toast' + (isError ? ' error' : '');
  item.textContent = msg;
  wrap.appendChild(item);
  setTimeout(() => item.remove(), 3200);
}

function openModal({ title, bodyHtml, footHtml = '' }) {
  closeModal();
  const el = document.createElement('div');
  el.className = 'modal-backdrop';
  el.id = 'activeModal';
  el.innerHTML = `
    <div class="modal" role="dialog" aria-modal="true">
      <div class="modal-head">
        <h2>${esc(title)}</h2>
        <button type="button" class="btn outline sm" id="modalCloseBtn">Close</button>
      </div>
      <div class="modal-body">${bodyHtml}</div>
      ${footHtml ? `<div class="modal-foot">${footHtml}</div>` : ''}
    </div>`;
  document.body.appendChild(el);
  el.querySelector('#modalCloseBtn').addEventListener('click', closeModal);
  el.addEventListener('click', e => { if (e.target === el) closeModal(); });
  return el;
}

function closeModal() {
  const existing = document.getElementById('activeModal');
  if (existing) existing.remove();
}

async function loadPage(endpoint, render, opts = {}) {
  const app = document.getElementById('app');
  try {
    const session = await api('auth.php?action=me', { skipAuthRedirect: true });
    if (!session.authenticated || !session.user) {
      location.replace('login.html');
      return;
    }
    currentUser = session.user;
    renderShell(currentUser);

    if (opts.roles && !opts.roles.includes(currentUser.role)) {
      app.innerHTML = `
        <div class="card">
          <h2>Access Restricted</h2>
          <p class="subtitle">This section is only available to administrator accounts.</p>
          <p style="margin-top:14px"><a class="btn" href="index.html">Return to Dashboard</a></p>
        </div>`;
      return;
    }

    app.innerHTML = '<div class="loading">Loading workspace data...</div>';
    const data = await api(endpoint);
    app.innerHTML = '';
    render(data, app, currentUser);
  } catch (e) {
    if (e.message === 'Session expired') return;
    app.innerHTML = `<div class="alert error"><strong>Could not load page data.</strong> ${esc(e.message)}</div>`;
  }
}
