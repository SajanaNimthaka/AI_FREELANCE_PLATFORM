<?php
require __DIR__ . '/../db.php';
require __DIR__ . '/../auth.php';

// Clients with their project count (Admin only)
run(function () {
    require_role(['admin']);
    return db_all("SELECT c.client_id, c.organization_name, c.contact_name, c.industry, c.company_size,
                          c.email, c.status,
                          (SELECT COUNT(*) FROM Project p WHERE p.client_id = c.client_id) AS project_count
                   FROM Client c ORDER BY c.organization_name");
});
