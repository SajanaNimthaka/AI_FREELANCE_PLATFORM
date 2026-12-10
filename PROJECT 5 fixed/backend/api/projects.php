<?php
require __DIR__ . '/../db.php';
require __DIR__ . '/../auth.php';

run(function () {
    $method = $_SERVER['REQUEST_METHOD'] ?? 'GET';

    if ($method === 'GET') {
        require_auth();
        return db_all("SELECT p.project_id, p.client_id, p.title, p.description, p.budget_min, p.budget_max,
                              p.deadline, p.status, p.priority, c.organization_name
                       FROM Project p JOIN Client c ON p.client_id = c.client_id
                       ORDER BY p.created_at DESC, p.project_id DESC");
    }

    if ($method === 'POST') {
        $user = require_role(['client', 'admin']);
        $body = read_json();

        $title = trim((string) ($body['title'] ?? ''));
        $description = trim((string) ($body['description'] ?? ''));
        $budgetMin = $body['budget_min'] !== null && $body['budget_min'] !== '' ? (float) $body['budget_min'] : null;
        $budgetMax = $body['budget_max'] !== null && $body['budget_max'] !== '' ? (float) $body['budget_max'] : null;
        $deadline = trim((string) ($body['deadline'] ?? ''));
        $priority = (string) ($body['priority'] ?? 'Medium');
        $estHours = $body['estimated_hours'] !== null && $body['estimated_hours'] !== '' ? (int) $body['estimated_hours'] : null;
        $skillIds = is_array($body['skill_ids'] ?? null) ? $body['skill_ids'] : [];

        if ($title === '' || $description === '') {
            json_out(['error' => 'Project title and description are required.'], 400);
        }
        if ($budgetMin !== null && $budgetMin < 0) {
            json_out(['error' => 'Minimum budget cannot be negative.'], 400);
        }
        if ($budgetMax !== null && $budgetMax < 0) {
            json_out(['error' => 'Maximum budget cannot be negative.'], 400);
        }
        if ($budgetMin !== null && $budgetMax !== null && $budgetMin > $budgetMax) {
            json_out(['error' => 'Minimum budget cannot exceed maximum budget.'], 400);
        }
        if (!in_array($priority, ['Low', 'Medium', 'High', 'Urgent'], true)) {
            $priority = 'Medium';
        }

        $clientId = $user['role'] === 'client' ? (int) $user['id'] : (int) ($body['client_id'] ?? 1);
        $clientExists = db_value("SELECT COUNT(*) FROM Client WHERE client_id = ?", [$clientId]);
        if (!$clientExists) {
            json_out(['error' => 'Selected client was not found.'], 404);
        }

        $now = date('Y-m-d H:i:s');
        $projectId = db_insert(
            "INSERT INTO Project (client_id, title, description, budget_min, budget_max, deadline, status, priority, estimated_hours, created_at, updated_at)
             VALUES (?, ?, ?, ?, ?, ?, 'Open', ?, ?, ?, ?)",
            [
                $clientId,
                $title,
                $description,
                $budgetMin,
                $budgetMax,
                $deadline !== '' ? $deadline : null,
                $priority,
                $estHours,
                $now,
                $now,
            ]
        );

        foreach ($skillIds as $sid) {
            $sid = (int) $sid;
            if ($sid > 0) {
                db_exec("INSERT INTO ProjectSkill (project_id, skill_id, importance) VALUES (?, ?, 'Required')", [$projectId, $sid]);
            }
        }

        json_out(['project_id' => $projectId, 'message' => 'Project published successfully.'], 201);
    }

    json_out(['error' => 'Method not allowed'], 405);
});
