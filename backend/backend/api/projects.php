<?php
require __DIR__ . '/../db.php';
// List of all projects
run(function () {
    return db_all("SELECT p.project_id, p.title, p.description, p.budget_min, p.budget_max,
                          p.deadline, p.status, p.priority, c.organization_name
                   FROM Project p JOIN Client c ON p.client_id = c.client_id
                   ORDER BY p.created_at DESC, p.project_id DESC");
});
