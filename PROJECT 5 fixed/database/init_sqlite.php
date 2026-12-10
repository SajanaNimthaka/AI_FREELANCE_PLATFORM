<?php
/**
 * Builds database/ai_freelance.db (SQLite) from sqlite_schema.sql + sample_data.sql.
 * Usage (from the project root):  php database/init_sqlite.php
 */
$dir = __DIR__;
$dbFile = $dir . '/ai_freelance.db';
if (file_exists($dbFile)) unlink($dbFile);
$pdo = new PDO('sqlite:' . $dbFile);
$pdo->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);
$schema = file_get_contents($dir . '/sqlite_schema.sql');
$data   = file_get_contents($dir . '/sample_data.sql');
$pdo->exec(str_replace('-- @@DATA@@', $data, $schema));
echo "Created $dbFile\n";
foreach (['Client','Freelancer','AISkill','AIService','FreelancerSkill','FreelancerService','Project',
          'ProjectSkill','Proposal','Assignment','Payment','Review','Admin'] as $t) {
    echo str_pad($t, 18) . $pdo->query("SELECT COUNT(*) FROM $t")->fetchColumn() . "\n";
}
