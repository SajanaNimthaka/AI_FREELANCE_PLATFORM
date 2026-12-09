<?php
require __DIR__ . '/../db.php';
// Active freelancers with their skills and average client rating
run(function () {
    $list = db_all("SELECT f.freelancer_id, f.full_name, f.bio, f.hourly_rate, f.experience_years,
                           f.location, f.availability,
                           (SELECT AVG(CAST(r.rating AS FLOAT))
                            FROM Review r JOIN Assignment a ON r.assignment_id = a.assignment_id
                            WHERE a.freelancer_id = f.freelancer_id AND r.reviewer_type = 'Client') AS avg_rating
                    FROM Freelancer f WHERE f.status = 'Active' ORDER BY f.full_name");
    $skillRows = db_all("SELECT fs.freelancer_id, s.skill_name
                         FROM FreelancerSkill fs JOIN AISkill s ON fs.skill_id = s.skill_id
                         ORDER BY s.skill_name");
    $map = [];
    foreach ($skillRows as $r) $map[$r['freelancer_id']][] = $r['skill_name'];
    foreach ($list as &$f) {
        $f['skills'] = $map[$f['freelancer_id']] ?? [];
        $f['avg_rating'] = $f['avg_rating'] !== null ? round((float) $f['avg_rating'], 1) : null;
    }
    return $list;
});
