<?php
require __DIR__ . '/../db.php';
require __DIR__ . '/../auth.php';

run(function () {
    $method = $_SERVER['REQUEST_METHOD'] ?? 'GET';
    $action = $_GET['action'] ?? ($method === 'GET' ? 'me' : 'login');

    if ($method === 'GET' && $action === 'me') {
        $user = current_user();
        return ['authenticated' => (bool) $user, 'user' => $user];
    }

    if ($method === 'POST' && $action === 'logout') {
        init_session();
        $_SESSION = [];
        if (ini_get('session.use_cookies')) {
            $p = session_get_cookie_params();
            setcookie(session_name(), '', time() - 42000, $p['path'], $p['domain'], $p['secure'], $p['httponly']);
        }
        session_destroy();
        return ['ok' => true];
    }

    if ($method === 'POST' && $action === 'login') {
        $body = read_json();
        $email = trim((string) ($body['email'] ?? ''));
        $password = (string) ($body['password'] ?? '');

        if ($email === '' || $password === '') {
            json_out(['error' => 'Email and password are required.'], 400);
        }

        init_session();

        // 1. Check Admin accounts
        $admin = db_one(
            "SELECT admin_id, full_name, email, password_hash, role, status
             FROM Admin WHERE LOWER(email) = LOWER(?)",
            [$email]
        );
        if ($admin) {
            if (!verify_password($password, $admin['password_hash'])) {
                json_out(['error' => 'Invalid email or password.'], 401);
            }
            if ($admin['status'] !== 'Active') {
                json_out(['error' => 'This admin account is inactive.'], 403);
            }
            session_regenerate_id(true);
            $_SESSION['user'] = [
                'id'           => (int) $admin['admin_id'],
                'name'         => $admin['full_name'],
                'email'        => $admin['email'],
                'role'         => 'admin',
                'sub_role'     => $admin['role'],
                'account_type' => 'admin',
            ];
            return ['authenticated' => true, 'user' => $_SESSION['user']];
        }

        // 2. Check Client accounts
        $client = db_one(
            "SELECT client_id, organization_name, contact_name, email, password_hash, status
             FROM Client WHERE LOWER(email) = LOWER(?)",
            [$email]
        );
        if ($client) {
            if (!verify_password($password, $client['password_hash'])) {
                json_out(['error' => 'Invalid email or password.'], 401);
            }
            if ($client['status'] !== 'Active') {
                json_out(['error' => 'Your client account is currently ' . strtolower($client['status']) . '.'], 403);
            }
            session_regenerate_id(true);
            $_SESSION['user'] = [
                'id'           => (int) $client['client_id'],
                'name'         => $client['contact_name'],
                'organization' => $client['organization_name'],
                'email'        => $client['email'],
                'role'         => 'client',
                'account_type' => 'user',
            ];
            return ['authenticated' => true, 'user' => $_SESSION['user']];
        }

        $freelancer = db_one(
            "SELECT freelancer_id, full_name, email, password_hash, availability, hourly_rate, status
             FROM Freelancer WHERE LOWER(email) = LOWER(?)",
            [$email]
        );
        if ($freelancer) {
            if (!verify_password($password, $freelancer['password_hash'])) {
                json_out(['error' => 'Invalid email or password.'], 401);
            }
            if ($freelancer['status'] !== 'Active') {
                json_out(['error' => 'Your freelancer account is currently ' . strtolower($freelancer['status']) . '.'], 403);
            }
            session_regenerate_id(true);
            $_SESSION['user'] = [
                'id'           => (int) $freelancer['freelancer_id'],
                'name'         => $freelancer['full_name'],
                'email'        => $freelancer['email'],
                'role'         => 'freelancer',
                'availability' => $freelancer['availability'],
                'hourly_rate'  => (float) $freelancer['hourly_rate'],
                'account_type' => 'user',
            ];
            return ['authenticated' => true, 'user' => $_SESSION['user']];
        }

        json_out(['error' => 'Invalid email or password.'], 401);
    }

    if ($method === 'POST' && $action === 'register') {
        $body = read_json();
        $userType = (string) ($body['user_type'] ?? 'client');
        $email = trim((string) ($body['email'] ?? ''));
        $password = (string) ($body['password'] ?? '');
        $phone = trim((string) ($body['phone'] ?? ''));

        if (!filter_var($email, FILTER_VALIDATE_EMAIL)) {
            json_out(['error' => 'Please enter a valid email address.'], 400);
        }
        if (strlen($password) < 6) {
            json_out(['error' => 'Password must be at least 6 characters.'], 400);
        }

        $existsClient = db_value("SELECT COUNT(*) FROM Client WHERE LOWER(email) = LOWER(?)", [$email]);
        $existsFreelancer = db_value("SELECT COUNT(*) FROM Freelancer WHERE LOWER(email) = LOWER(?)", [$email]);
        $existsAdmin = db_value("SELECT COUNT(*) FROM Admin WHERE LOWER(email) = LOWER(?)", [$email]);
        if ($existsClient || $existsFreelancer || $existsAdmin) {
            json_out(['error' => 'An account with this email already exists.'], 409);
        }

        $hash = password_hash($password, PASSWORD_DEFAULT);
        init_session();

        if ($userType === 'client') {
            $org = trim((string) ($body['organization_name'] ?? ''));
            $contact = trim((string) ($body['contact_name'] ?? ''));
            $industry = trim((string) ($body['industry'] ?? 'Technology'));
            $size = (string) ($body['company_size'] ?? 'SME');
            if ($org === '' || $contact === '') {
                json_out(['error' => 'Organization name and contact name are required.'], 400);
            }
            if (!in_array($size, ['Startup', 'SME', 'Enterprise', 'Individual'], true)) {
                $size = 'SME';
            }

            $id = db_insert(
                "INSERT INTO Client (organization_name, contact_name, email, password_hash, phone, industry, company_size, status)
                 VALUES (?, ?, ?, ?, ?, ?, ?, 'Active')",
                [$org, $contact, $email, $hash, $phone !== '' ? $phone : null, $industry !== '' ? $industry : null, $size]
            );
            session_regenerate_id(true);
            $_SESSION['user'] = [
                'id'           => $id,
                'name'         => $contact,
                'organization' => $org,
                'email'        => $email,
                'role'         => 'client',
                'account_type' => 'user',
            ];
            json_out(['authenticated' => true, 'user' => $_SESSION['user']], 201);
        }

        if ($userType === 'freelancer') {
            $fullName = trim((string) ($body['full_name'] ?? ''));
            $location = trim((string) ($body['location'] ?? 'Colombo, Sri Lanka'));
            $bio = trim((string) ($body['bio'] ?? ''));
            $expYears = max(0, (float) ($body['experience_years'] ?? 1));
            $hourlyRate = max(0, (float) ($body['hourly_rate'] ?? 15000));
            if ($fullName === '') {
                json_out(['error' => 'Full name is required.'], 400);
            }

            $id = db_insert(
                "INSERT INTO Freelancer (full_name, email, password_hash, phone, bio, experience_years, hourly_rate, location, availability, status)
                 VALUES (?, ?, ?, ?, ?, ?, ?, ?, 'Available', 'Active')",
                [$fullName, $email, $hash, $phone !== '' ? $phone : null, $bio !== '' ? $bio : null, $expYears, $hourlyRate, $location !== '' ? $location : null]
            );
            session_regenerate_id(true);
            $_SESSION['user'] = [
                'id'           => $id,
                'name'         => $fullName,
                'email'        => $email,
                'role'         => 'freelancer',
                'availability' => 'Available',
                'hourly_rate'  => $hourlyRate,
                'account_type' => 'user',
            ];
            json_out(['authenticated' => true, 'user' => $_SESSION['user']], 201);
        }

        json_out(['error' => 'Invalid account type.'], 400);
    }

    json_out(['error' => 'Method not allowed'], 405);
});
