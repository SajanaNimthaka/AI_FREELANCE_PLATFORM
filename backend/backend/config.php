<?php
/**
 * Database configuration (Member 5).
 * Default = SQLite file so the demo works with no setup.
 * To use Microsoft SQL Server: set 'driver' => 'sqlsrv' and fill the 'sqlsrv' block.
 * (Needs the pdo_sqlsrv PHP extension + ODBC Driver for SQL Server.)
 */
return [
    'driver' => 'sqlite',   // 'sqlite' or 'sqlsrv'

    'sqlite' => [
        'path' => __DIR__ . '/../../database/ai_freelance.db',
    ],

    'sqlsrv' => [
        'server'   => 'localhost',            // e.g. localhost\SQLEXPRESS
        'database' => 'ai_freelance_platform',
        'user'     => 'sa',
        'password' => 'YourPassword',
    ],
];
