# AI Projects and Services Freelancing Platform (PUSL2019 C1)

Database (Microsoft SQL Server) + web application (PHP back end with session authentication, HTML/CSS/JavaScript front end). All financial figures are stored and displayed in Sri Lankan Rupees (`LKR`).

## Folder structure

```
index.php                    redirects to login or dashboard based on session
FULL_schema_sqlserver.sql    MAIN DATABASE SCRIPT (tables, indexes, LKR data, UDFs, views, triggers, procedures)
backend/
  config.php                 database settings (sqlite or sqlsrv)
  db.php                     connection + query helpers + JSON output
  auth.php                   PHP session management, password verification, RBAC helpers
  api/                       auth, admin, clients, freelancers, projects, project, skills, reports, stats (JSON)
frontend/                    9 HTML pages (incl. login.html, admin.html), css/style.css, js/*.js
database/
  sqlite_schema.sql          SQLite version of the schema, views and triggers (demo database)
  sample_data.sql            sample data in LKR with PBKDF2 password hashes
  init_sqlite.php            builds database/ai_freelance.db
  ai_freelance.db            ready-made SQLite database
```

## 1. Create the SQL Server database
Open `FULL_schema_sqlserver.sql` in SQL Server Management Studio and run it (F5). It drops and recreates `ai_freelance_platform`.

## 2. Run the web application (needs PHP 8 with pdo_sqlite or pdo_sqlsrv)
From the project root:

```
php -S localhost:8080
```

(If using XAMPP on Windows, run `C:\xampp\php\php.exe -S localhost:8080` or place the folder under `htdocs`.)

Open http://localhost:8080/

## 3. Sign-in accounts (seeded demo data)
- **Admin Login**: `admin@aifreelance.com` / `Admin@123` (also `nimali@aifreelance.com`, `kasun@aifreelance.com`)
- **User Login (Client)**: `sarah@technova.com` / `User@123` (or register a new Client via Sign Up)
- **User Login (Freelancer)**: `alex.rivera@email.com` / `User@123` (or register a new Freelancer via Sign Up)

### Option A - SQLite (default, no setup)
`database/ai_freelance.db` is included. To rebuild it: `php database/init_sqlite.php`.

### Option B - SQL Server (the graded database)
1. Install the `pdo_sqlsrv` PHP extension and the Microsoft ODBC Driver for SQL Server.
2. In `backend/config.php` set `'driver' => 'sqlsrv'` and fill the `sqlsrv` block (server, database `ai_freelance_platform`, user, password).
3. Run `php -S localhost:8080` again. The pages now read the SQL Server views and tables.
