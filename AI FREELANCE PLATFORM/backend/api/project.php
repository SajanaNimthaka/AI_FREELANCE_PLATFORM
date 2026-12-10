<?php
require __DIR__ . '/../db.php';
require __DIR__ . '/../auth.php';

run(function () {
    $method = $_SERVER['REQUEST_METHOD'] ?? 'GET';

    if ($method === 'GET') {
        $user = require_auth();
        $id = (int) ($_GET['id'] ?? 0);

        $project = db_one("SELECT p.*, c.organization_name, c.contact_name, c.email AS client_email
                           FROM Project p JOIN Client c ON p.client_id = c.client_id
                           WHERE p.project_id = ?", [$id]);
        if (!$project) json_out(['error' => 'Project not found'], 404);

        $skills = db_all("SELECT s.skill_id, s.skill_name, s.category, ps.importance
                          FROM ProjectSkill ps JOIN AISkill s ON ps.skill_id = s.skill_id
                          WHERE ps.project_id = ?", [$id]);
        $proposals = db_all("SELECT pr.proposal_id, pr.freelancer_id, pr.proposed_amount, pr.estimated_days, pr.status,
                                    pr.cover_letter, pr.submitted_at, f.full_name, f.hourly_rate, f.location
                             FROM Proposal pr JOIN Freelancer f ON pr.freelancer_id = f.freelancer_id
                             WHERE pr.project_id = ? ORDER BY pr.submitted_at DESC", [$id]);
        $assignment = db_one("SELECT a.*, f.full_name
                              FROM Assignment a JOIN Freelancer f ON a.freelancer_id = f.freelancer_id
                              WHERE a.project_id = ?", [$id]);
        $payments = $assignment
            ? db_all("SELECT * FROM Payment WHERE assignment_id = ? ORDER BY payment_date", [$assignment['assignment_id']])
            : [];

        $alreadyProposed = false;
        if ($user['role'] === 'freelancer') {
            foreach ($proposals as $pr) {
                if ((int) $pr['freelancer_id'] === (int) $user['id']) {
                    $alreadyProposed = true;
                    break;
                }
            }
        }

        $permissions = [
            'can_submit_proposal' => $user['role'] === 'freelancer' && $project['status'] === 'Open' && !$alreadyProposed,
            'already_proposed'    => $alreadyProposed,
            'can_accept_proposal' => ($user['role'] === 'admin' || ($user['role'] === 'client' && (int) $project['client_id'] === (int) $user['id']))
                                      && !$assignment
                                      && in_array($project['status'], ['Open', 'Under Review'], true),
            'can_update_status'   => $user['role'] === 'admin',
        ];

        return compact('project', 'skills', 'proposals', 'assignment', 'payments', 'permissions');
    }

    if ($method === 'POST') {
        $user = require_auth();
        $body = read_json();
        $action = (string) ($body['action'] ?? '');

        if ($action === 'submit_proposal') {
            $user = require_role(['freelancer']);
            $projectId = (int) ($body['project_id'] ?? 0);
            $amount = (float) ($body['proposed_amount'] ?? 0);
            $days = (int) ($body['estimated_days'] ?? 0);
            $cover = trim((string) ($body['cover_letter'] ?? ''));

            $project = db_one("SELECT project_id, status FROM Project WHERE project_id = ?", [$projectId]);
            if (!$project) json_out(['error' => 'Project not found.'], 404);
            if ($project['status'] !== 'Open') {
                json_out(['error' => 'Proposals can only be submitted for open projects.'], 400);
            }
            if ($amount <= 0) {
                json_out(['error' => 'Proposed amount in LKR must be greater than zero.'], 400);
            }
            if ($days <= 0) {
                json_out(['error' => 'Estimated days must be at least 1.'], 400);
            }
            $existing = db_value("SELECT COUNT(*) FROM Proposal WHERE project_id = ? AND freelancer_id = ?", [$projectId, $user['id']]);
            if ($existing) {
                json_out(['error' => 'You have already submitted a proposal for this project.'], 409);
            }

            $pid = db_insert(
                "INSERT INTO Proposal (project_id, freelancer_id, proposed_amount, cover_letter, estimated_days, status, submitted_at)
                 VALUES (?, ?, ?, ?, ?, 'Submitted', ?)",
                [$projectId, $user['id'], $amount, $cover !== '' ? $cover : null, $days, date('Y-m-d H:i:s')]
            );
            json_out(['proposal_id' => $pid, 'message' => 'Proposal submitted.'], 201);
        }

        if ($action === 'accept_proposal') {
            $proposalId = (int) ($body['proposal_id'] ?? 0);
            $prop = db_one(
                "SELECT pr.*, p.client_id, p.status AS project_status
                 FROM Proposal pr JOIN Project p ON pr.project_id = p.project_id
                 WHERE pr.proposal_id = ?",
                [$proposalId]
            );
            if (!$prop) json_out(['error' => 'Proposal not found.'], 404);

            $isOwner = $user['role'] === 'client' && (int) $prop['client_id'] === (int) $user['id'];
            if ($user['role'] !== 'admin' && !$isOwner) {
                json_out(['error' => 'Only the project owner or an admin can accept proposals.'], 403);
            }

            $existingAssign = db_value("SELECT COUNT(*) FROM Assignment WHERE project_id = ?", [$prop['project_id']]);
            if ($existingAssign) {
                json_out(['error' => 'This project already has an active assignment.'], 409);
            }

            $startDate = date('Y-m-d');
            $days = max(1, (int) ($prop['estimated_days'] ?? 30));
            $endDate = date('Y-m-d', strtotime("+$days days"));

            $aid = db_insert(
                "INSERT INTO Assignment (project_id, freelancer_id, proposal_id, agreed_amount, start_date, expected_end_date, status, assigned_at)
                 VALUES (?, ?, ?, ?, ?, ?, 'Active', ?)",
                [$prop['project_id'], $prop['freelancer_id'], $proposalId, $prop['proposed_amount'], $startDate, $endDate, date('Y-m-d H:i:s')]
            );
            return ['assignment_id' => $aid, 'message' => 'Proposal accepted and freelancer assigned.'];
        }

        if ($action === 'update_status') {
            require_role(['admin']);
            $projectId = (int) ($body['project_id'] ?? 0);
            $status = (string) ($body['status'] ?? '');
            $allowed = ['Open', 'Under Review', 'Assigned', 'In Progress', 'Completed', 'Cancelled'];
            if (!in_array($status, $allowed, true)) {
                json_out(['error' => 'Invalid project status.'], 400);
            }
            $updated = db_exec(
                "UPDATE Project SET status = ?, updated_at = ? WHERE project_id = ?",
                [$status, date('Y-m-d H:i:s'), $projectId]
            );
            if (!$updated) json_out(['error' => 'Project not found.'], 404);
            return ['ok' => true, 'status' => $status];
        }

        json_out(['error' => 'Unsupported action.'], 400);
    }

    json_out(['error' => 'Method not allowed'], 405);
});
