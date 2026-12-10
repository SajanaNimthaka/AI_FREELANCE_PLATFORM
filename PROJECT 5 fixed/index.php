<?php
require __DIR__ . '/backend/auth.php';

if (current_user()) {
    header('Location: frontend/index.html');
} else {
    header('Location: frontend/login.html');
}
exit;
