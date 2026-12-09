<?php
require __DIR__ . '/../db.php';
// Dashboard: KPI numbers, recent projects, top skills
run(function () {
    $recent = db_all("SELECT p.project_id, p.title, p.status, p.budget_max, c.organization_name
                      FROM Project p JOIN Client c ON p.client_id = c.client_id
                      ORDER BY p.created_at DESC, p.project_id DESC");
    $skills = db_all("SELECT skill_name, category, projects_requiring, freelancers_with_skill
                      FROM @dbo.vw_skill_demand ORDER BY projects_requiring DESC, skill_name");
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
    ];
});
