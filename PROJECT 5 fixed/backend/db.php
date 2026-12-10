<?php
/**
 * Database helper: connection + small query functions + JSON output.
 */
function get_db(): PDO {
    static $pdo = null;
    if ($pdo) return $pdo;
    $cfg = require __DIR__ . '/config.php';
    if ($cfg['driver'] === 'sqlsrv') {
        $c = $cfg['sqlsrv'];
        $pdo = new PDO("sqlsrv:Server={$c['server']};Database={$c['database']};TrustServerCertificate=1",
                       $c['user'], $c['password']);
    } else {
        $path = $cfg['sqlite']['path'];
        if (!file_exists($path)) {
            json_out(['error' => 'Database not found. Run: php database/init_sqlite.php'], 500);
        }
        $pdo = new PDO('sqlite:' . $path);
        $pdo->exec('PRAGMA foreign_keys = ON');
    }
    $pdo->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);
    $pdo->setAttribute(PDO::ATTR_DEFAULT_FETCH_MODE, PDO::FETCH_ASSOC);
    return $pdo;
}

/** Run a query, return all rows. Write "@dbo." before view names (SQL Server needs "dbo."). */
function db_all(string $sql, array $params = []): array {
    $cfg = require __DIR__ . '/config.php';
    $sql = str_replace('@dbo.', $cfg['driver'] === 'sqlsrv' ? 'dbo.' : '', $sql);
    $st = get_db()->prepare($sql);
    $st->execute($params);
    return $st->fetchAll();
}

function db_one(string $sql, array $params = []): ?array {
    $rows = db_all($sql, $params);
    return $rows[0] ?? null;
}

function db_value(string $sql, array $params = []) {
    $row = db_one($sql, $params);
    return $row ? array_values($row)[0] : null;
}

function db_exec(string $sql, array $params = []): int {
    $cfg = require __DIR__ . '/config.php';
    $sql = str_replace('@dbo.', $cfg['driver'] === 'sqlsrv' ? 'dbo.' : '', $sql);
    $st = get_db()->prepare($sql);
    $st->execute($params);
    return $st->rowCount();
}

function db_insert(string $sql, array $params = []): int {
    db_exec($sql, $params);
    return (int) get_db()->lastInsertId();
}

function read_json(): array {
    $raw = file_get_contents('php://input');
    if ($raw === false || trim($raw) === '') return [];
    $data = json_decode($raw, true);
    return is_array($data) ? $data : [];
}

function json_out($data, int $code = 200): void {
    http_response_code($code);
    header('Content-Type: application/json; charset=utf-8');
    echo json_encode($data, JSON_UNESCAPED_UNICODE);
    exit;
}

/** Wrap an endpoint so errors come back as JSON. */
function run(callable $fn): void {
    try {
        json_out($fn());
    } catch (Throwable $e) {
        json_out(['error' => $e->getMessage()], 500);
    }
}
