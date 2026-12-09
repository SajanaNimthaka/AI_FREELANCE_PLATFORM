// Shared helpers for every page (nav, API calls, formatting)
const API = '../backend/api/';

const PAGES = [
  ['index.html', 'Dashboard', 'dashboard'],
  ['projects.html', 'Projects', 'projects'],
  ['freelancers.html', 'Freelancers', 'freelancers'],
  ['clients.html', 'Clients', 'clients'],
  ['skills.html', 'Skills & Services', 'skills'],
  ['reports.html', 'Reports', 'reports'],
];

function renderLayout() {
  const current = document.body.dataset.page;
  const links = PAGES.map(([href, label, key]) =>
    `<a href="${href}" class="${key === current ? 'active' : ''}">${label}</a>`).join('');
  document.body.insertAdjacentHTML('afterbegin',
    `<header class="site-header"><div class="inner">
       <a class="brand" href="index.html">AI Freelance Hub</a>
       <nav class="nav">${links}</nav>
     </div></header>`);
  document.body.insertAdjacentHTML('beforeend',
    `<footer class="site-footer">AI Projects &amp; Services Freelancing Platform &mdash; PUSL2019</footer>`);
}

async function api(endpoint) {
  const res = await fetch(API + endpoint);
  const data = await res.json().catch(() => ({ error: 'Invalid response from server' }));
  if (!res.ok || data.error) throw new Error(data.error || 'Request failed');
  return data;
}

// Escape text before putting it in HTML
function esc(v) {
  return String(v ?? '').replace(/[&<>"']/g, c =>
    ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]));
}

function money(v, decimals = 0) {
  return '$' + Number(v || 0).toLocaleString('en-US',
    { minimumFractionDigits: decimals, maximumFractionDigits: decimals });
}

function badge(text, extra = '') {
  const cls = String(text ?? '').toLowerCase().replace(/\s+/g, '-');
  return `<span class="badge ${cls} ${extra}">${esc(text)}</span>`;
}

function shorten(text, n = 90) {
  text = String(text ?? '');
  return text.length > n ? text.slice(0, n) + '…' : text;
}

function table(headers, rowsHtml, numCols = []) {
  const head = headers.map((h, i) => `<th class="${numCols.includes(i) ? 'num' : ''}">${h}</th>`).join('');
  const body = rowsHtml || `<tr><td class="empty" colspan="${headers.length}">No records found</td></tr>`;
  return `<div class="table-wrap"><table><thead><tr>${head}</tr></thead><tbody>${body}</tbody></table></div>`;
}

// Load data for a page and draw it into <main id="app">
async function loadPage(endpoint, render) {
  renderLayout();
  const app = document.getElementById('app');
  app.innerHTML = '<div class="loading">Loading…</div>';
  try {
    const data = await api(endpoint);
    app.innerHTML = '';
    render(data, app);
  } catch (e) {
    app.innerHTML = `<div class="error"><strong>Could not load data.</strong> ${esc(e.message)}<br>
      <span class="small">Make sure you opened the site through the PHP server (see README).</span></div>`;
  }
}
