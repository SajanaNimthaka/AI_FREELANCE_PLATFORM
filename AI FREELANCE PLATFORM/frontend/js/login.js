(function () {
  const API = '../backend/api/';
  let isRegister = false;

  const errorBox = document.getElementById('authError');
  const loginForm = document.getElementById('loginForm');
  const regForm = document.getElementById('registerForm');
  const formTitle = document.getElementById('formTitle');
  const formSub = document.getElementById('formSub');
  const authSwitch = document.getElementById('authSwitch');

  // Redirect if already signed in
  fetch(API + 'auth.php?action=me', { credentials: 'same-origin' })
    .then(r => r.json())
    .then(d => { if (d && d.authenticated) location.replace('index.html'); })
    .catch(() => {});

  function showError(msg) {
    if (!msg) {
      errorBox.style.display = 'none';
      errorBox.textContent = '';
    } else {
      errorBox.style.display = 'block';
      errorBox.textContent = msg;
    }
  }

  function syncView() {
    showError('');
    if (isRegister) {
      loginForm.style.display = 'none';
      regForm.style.display = 'block';
      formTitle.textContent = 'Create an account';
      formSub.textContent = 'Register as a Client or Freelancer to start using the platform.';
      authSwitch.innerHTML = 'Already have an account? <a href="#" id="toggleMode">Sign in</a>';
    } else {
      loginForm.style.display = 'block';
      regForm.style.display = 'none';
      formTitle.textContent = 'Sign in to your account';
      formSub.textContent = 'Enter your email and password to continue.';
      authSwitch.innerHTML = 'New client or freelancer? <a href="#" id="toggleMode">Create an account</a>';
    }
    const toggleLink = document.getElementById('toggleMode');
    if (toggleLink) {
      toggleLink.addEventListener('click', (e) => {
        e.preventDefault();
        isRegister = !isRegister;
        syncView();
      });
    }
  }

  document.querySelectorAll('.pw-toggle').forEach(btn => {
    btn.addEventListener('click', () => {
      const inp = document.getElementById(btn.dataset.target);
      if (!inp) return;
      const show = inp.type === 'password';
      inp.type = show ? 'text' : 'password';
      btn.textContent = show ? 'Hide' : 'Show';
    });
  });

  const regRole = document.getElementById('regRole');
  regRole.addEventListener('change', () => {
    const isClient = regRole.value === 'client';
    document.getElementById('clientFields').style.display = isClient ? 'block' : 'none';
    document.getElementById('freelancerFields').style.display = isClient ? 'none' : 'block';
  });

  loginForm.addEventListener('submit', async (e) => {
    e.preventDefault();
    showError('');
    const btn = document.getElementById('loginSubmit');
    btn.disabled = true;
    btn.textContent = 'Signing in...';
    try {
      const res = await fetch(API + 'auth.php?action=login', {
        method: 'POST',
        credentials: 'same-origin',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
          email: document.getElementById('loginEmail').value.trim(),
          password: document.getElementById('loginPassword').value,
        }),
      });
      const data = await res.json().catch(() => ({ error: 'Unexpected server response.' }));
      if (!res.ok || data.error) throw new Error(data.error || 'Sign in failed.');
      location.replace(data.user && data.user.role === 'admin' ? 'admin.html' : 'index.html');
    } catch (err) {
      showError(err.message);
      btn.disabled = false;
      btn.textContent = 'Sign In';
    }
  });

  regForm.addEventListener('submit', async (e) => {
    e.preventDefault();
    showError('');
    const btn = document.getElementById('regSubmit');
    btn.disabled = true;
    btn.textContent = 'Creating account...';
    const userType = regRole.value;
    const payload = {
      user_type: userType,
      email: document.getElementById('regEmail').value.trim(),
      password: document.getElementById('regPassword').value,
    };
    if (userType === 'client') {
      payload.organization_name = document.getElementById('regOrg').value.trim();
      payload.contact_name = document.getElementById('regContact').value.trim();
      payload.industry = document.getElementById('regIndustry').value.trim();
      payload.company_size = document.getElementById('regSize').value;
    } else {
      payload.full_name = document.getElementById('regFullName').value.trim();
      payload.hourly_rate = document.getElementById('regRate').value;
      payload.experience_years = document.getElementById('regExp').value;
      payload.location = document.getElementById('regLocation').value.trim();
    }

    try {
      const res = await fetch(API + 'auth.php?action=register', {
        method: 'POST',
        credentials: 'same-origin',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(payload),
      });
      const data = await res.json().catch(() => ({ error: 'Unexpected server response.' }));
      if (!res.ok || data.error) throw new Error(data.error || 'Registration failed.');
      location.replace('index.html');
    } catch (err) {
      showError(err.message);
      btn.disabled = false;
      btn.textContent = 'Create User Account';
    }
  });

  syncView();
})();
