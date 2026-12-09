<?php
require __DIR__ . '/../db.php';
// Skill demand (view) + AI services catalogue
run(function () {
    return [
        'skills'   => db_all("SELECT skill_name, category, projects_requiring, freelancers_with_skill
                              FROM @dbo.vw_skill_demand ORDER BY projects_requiring DESC, skill_name"),
        'services' => db_all("SELECT service_name, description, base_price, typical_duration_days
                              FROM AIService ORDER BY service_name"),
    ];
});
