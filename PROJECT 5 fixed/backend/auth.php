<?php
/**
 * Session management, password verification, and role-based access helpers.
 */

function init_session(): void {
    if (session_status() === PHP_SESSION_ACTIVE) {
        return;
    }
    session_set_cookie_params([
        'lifetime' => 0,
        'path'     => '/',
        'httponly' => true,
        'samesite' => 'Lax',
    ]);
    session_start();
}

function verify_password(string $plain, string $stored): bool {
    if (str_starts_with($stored, 'pbkdf2_sha256$')) {
        $parts = explode('$', $stored);
        if (count($parts) !== 4) {
            return false;
        }
        $iterations = (int) $parts[1];
        $salt = $parts[2];
        $expected = $parts[3];
        if ($iterations <= 0 || $salt === '' || $expected === '') {
            return false;
        }
        $calc = hash_pbkdf2('sha256', $plain, $salt, $iterations);
        return hash_equals($expected, $calc);
    }
    return password_verify($plain, $stored);
}

function current_user(): ?array {
    init_session();
    return $_SESSION['user'] ?? null;
}

function require_auth(): array {
    $user = current_user();
    if (!$user) {
        json_out(['error' => 'Please sign in to continue.'], 401);
    }
    return $user;
}

function require_role(array $roles): array {
    $user = require_auth();
    if (!in_array($user['role'], $roles, true)) {
        json_out(['error' => 'You do not have permission to access this resource.'], 403);
    }
    return $user;
}
