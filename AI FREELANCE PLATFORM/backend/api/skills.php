<?php
require __DIR__ . '/../db.php';
require __DIR__ . '/../auth.php';

run(function () {
    $method = $_SERVER['REQUEST_METHOD'] ?? 'GET';

    if ($method === 'GET') {
        require_auth();
        return [
            'skills'   => db_all("SELECT skill_id, skill_name, category, projects_requiring, freelancers_with_skill
                                  FROM @dbo.vw_skill_demand ORDER BY projects_requiring DESC, skill_name"),
            'services' => db_all("SELECT service_id, service_name, description, base_price, typical_duration_days
                                  FROM AIService ORDER BY service_name"),
        ];
    }

    if ($method === 'POST') {
        require_role(['admin']);
        $body = read_json();
        $type = (string) ($body['type'] ?? '');

        if ($type === 'skill') {
            $name = trim((string) ($body['skill_name'] ?? ''));
            $category = trim((string) ($body['category'] ?? ''));
            $desc = trim((string) ($body['description'] ?? ''));
            if ($name === '' || $category === '') {
                json_out(['error' => 'Skill name and category are required.'], 400);
            }
            $id = db_insert(
                "INSERT INTO AISkill (skill_name, category, description, created_at) VALUES (?, ?, ?, ?)",
                [$name, $category, $desc !== '' ? $desc : null, date('Y-m-d H:i:s')]
            );
            json_out(['skill_id' => $id, 'message' => 'Skill added.'], 201);
        }

        if ($type === 'service') {
            $name = trim((string) ($body['service_name'] ?? ''));
            $desc = trim((string) ($body['description'] ?? ''));
            $price = (float) ($body['base_price'] ?? 0);
            $days = max(1, (int) ($body['typical_duration_days'] ?? 14));
            if ($name === '' || $price <= 0) {
                json_out(['error' => 'Service name and positive LKR base price are required.'], 400);
            }
            $id = db_insert(
                "INSERT INTO AIService (service_name, description, typical_duration_days, base_price, created_at) VALUES (?, ?, ?, ?, ?)",
                [$name, $desc !== '' ? $desc : null, $days, $price, date('Y-m-d H:i:s')]
            );
            json_out(['service_id' => $id, 'message' => 'Service added.'], 201);
        }

        json_out(['error' => 'Invalid type.'], 400);
    }

    json_out(['error' => 'Method not allowed'], 405);
});
