<?php
require __DIR__ . '/../db.php';
// One project with skills, proposals, assignment and payments:  project.php?id=1
run(function () {
    $id = (int) ($_GET['id'] ?? 0);
    $project = db_one("SELECT p.*, c.organization_name, c.contact_name, c.email AS client_email
                       FROM Project p JOIN Client c ON p.client_id = c.client_id
                       WHERE p.project_id = ?", [$id]);
    if (!$project) json_out(['error' => 'Project not found'], 404);

    $skills = db_all("SELECT s.skill_name, s.category, ps.importance
                      FROM ProjectSkill ps JOIN AISkill s ON ps.skill_id = s.skill_id
                      WHERE ps.project_id = ?", [$id]);
    $proposals = db_all("SELECT pr.proposal_id, pr.proposed_amount, pr.estimated_days, pr.status,
                                pr.cover_letter, pr.submitted_at, f.full_name, f.hourly_rate, f.location
                         FROM Proposal pr JOIN Freelancer f ON pr.freelancer_id = f.freelancer_id
                         WHERE pr.project_id = ? ORDER BY pr.submitted_at DESC", [$id]);
    $assignment = db_one("SELECT a.*, f.full_name
                          FROM Assignment a JOIN Freelancer f ON a.freelancer_id = f.freelancer_id
                          WHERE a.project_id = ?", [$id]);
    $payments = $assignment
        ? db_all("SELECT * FROM Payment WHERE assignment_id = ? ORDER BY payment_date", [$assignment['assignment_id']])
        : [];

    return compact('project', 'skills', 'proposals', 'assignment', 'payments');
});
