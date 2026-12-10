<?php
require __DIR__ . '/../db.php';
require __DIR__ . '/../auth.php';

// Reports built from the database views (Admin only)
run(function () {
    require_role(['admin']);
    return [
        'freelancers' => db_all("SELECT * FROM @dbo.vw_freelancer_summary ORDER BY total_earnings DESC"),
        'clients'     => db_all("SELECT * FROM @dbo.vw_client_project_summary ORDER BY total_spend DESC"),
        'payments'    => db_all("SELECT * FROM @dbo.vw_project_payment_summary WHERE agreed_amount IS NOT NULL"),
    ];
});
