<?php
require __DIR__ . '/../db.php';
require __DIR__ . '/../auth.php';

run(function () {
    $method = $_SERVER['REQUEST_METHOD'] ?? 'GET';

    if ($method === 'GET') {
        $user = require_auth();
        $where = $user['role'] === 'admin' ? '' : "WHERE f.status = 'Active'";
        $list = db_all("SELECT f.freelancer_id, f.full_name, f.email, f.bio, f.hourly_rate, f.experience_years,
                               f.location, f.availability, f.status,
                               (SELECT AVG(CAST(r.rating AS FLOAT))
                                FROM Review r JOIN Assignment a ON r.assignment_id = a.assignment_id
                                WHERE a.freelancer_id = f.freelancer_id AND r.reviewer_type = 'Client') AS avg_rating
                        FROM Freelancer f $where ORDER BY f.full_name");
        $skillRows = db_all("SELECT fs.freelancer_id, s.skill_name
                             FROM FreelancerSkill fs JOIN AISkill s ON fs.skill_id = s.skill_id
                             ORDER BY s.skill_name");
        $map = [];
        foreach ($skillRows as $r) $map[$r['freelancer_id']][] = $r['skill_name'];
        foreach ($list as &$f) {
            if ($user['role'] !== 'admin') {
                unset($f['email']);
            }
            $f['skills'] = $map[$f['freelancer_id']] ?? [];
            $f['avg_rating'] = $f['avg_rating'] !== null ? round((float) $f['avg_rating'], 1) : null;
        }
        return $list;
    }

    if ($method === 'POST') {
        $user = require_role(['freelancer']);
        $body = read_json();
        $availability = (string) ($body['availability'] ?? '');
        $rate = isset($body['hourly_rate']) && $body['hourly_rate'] !== '' ? (float) $body['hourly_rate'] : null;

        if (!in_array($availability, ['Available', 'Busy', 'Not Available'], true)) {
            json_out(['error' => 'Invalid availability value.'], 400);
        }
        if ($rate !== null && $rate < 0) {
            json_out(['error' => 'Hourly rate cannot be negative.'], 400);
        }

        if ($rate !== null) {
            db_exec(
                "UPDATE Freelancer SET availability = ?, hourly_rate = ?, updated_at = ? WHERE freelancer_id = ?",
                [$availability, $rate, date('Y-m-d H:i:s'), $user['id']]
            );
            $_SESSION['user']['hourly_rate'] = $rate;
        } else {
            db_exec(
                "UPDATE Freelancer SET availability = ?, updated_at = ? WHERE freelancer_id = ?",
                [$availability, date('Y-m-d H:i:s'), $user['id']]
            );
        }
        $_SESSION['user']['availability'] = $availability;

        return ['ok' => true, 'user' => $_SESSION['user']];
    }

    json_out(['error' => 'Method not allowed'], 405);
});
