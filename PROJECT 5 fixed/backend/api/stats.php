<?php
require __DIR__ . '/../db.php';
require __DIR__ . '/../auth.php';

// Dashboard: KPI numbers, recent projects, top skills, plus role context
run(function () {
    $user = require_auth();

    $recent = db_all("SELECT p.project_id, p.client_id, p.title, p.status, p.budget_max, c.organization_name
                      FROM Project p JOIN Client c ON p.client_id = c.client_id
                      ORDER BY p.created_at DESC, p.project_id DESC");
    $skills = db_all("SELECT skill_name, category, projects_requiring, freelancers_with_skill
                      FROM @dbo.vw_skill_demand ORDER BY projects_requiring DESC, skill_name");

    $userSummary = [];
    if ($user['role'] === 'client') {
        $userSummary = [
            'my_projects'      => (int) db_value("SELECT COUNT(*) FROM Project WHERE client_id = ?", [$user['id']]),
            'my_open_projects' => (int) db_value("SELECT COUNT(*) FROM Project WHERE client_id = ? AND status = 'Open'", [$user['id']]),
        ];
    } elseif ($user['role'] === 'freelancer') {
        $userSummary = [
            'my_proposals'   => (int) db_value("SELECT COUNT(*) FROM Proposal WHERE freelancer_id = ?", [$user['id']]),
            'my_assignments' => (int) db_value("SELECT COUNT(*) FROM Assignment WHERE freelancer_id = ? AND status = 'Active'", [$user['id']]),
        ];
    } else {
        $userSummary = [
            'pending_payments' => (int) db_value("SELECT COUNT(*) FROM Payment WHERE status = 'Pending'"),
            'admin_accounts'   => (int) db_value("SELECT COUNT(*) FROM Admin WHERE status = 'Active'"),
        ];
    }

    return [
        'stats' => [
            'projects'    => (int) db_value("SELECT COUNT(*) FROM Project"),
            'open'        => (int) db_value("SELECT COUNT(*) FROM Project WHERE status = 'Open'"),
            'freelancers' => (int) db_value("SELECT COUNT(*) FROM Freelancer WHERE status = 'Active'"),
            'clients'     => (int) db_value("SELECT COUNT(*) FROM Client WHERE status = 'Active'"),
            'proposals'   => (int) db_value("SELECT COUNT(*) FROM Proposal"),
            'revenue'     => (float) db_value("SELECT COALESCE(SUM(amount),0) FROM Payment WHERE status = 'Completed'"),
        ],
        'recent_projects' => array_slice($recent, 0, 6),
        'top_skills'      => array_slice($skills, 0, 5),
        'user_summary'    => $userSummary,
    ];
});
