# Freelance Project Management - Backend API

This is the PHP backend for our project management system. It handles database connections and provides simple JSON endpoints for managing clients, freelancers, projects, skills, and reports.

## Folder Structure

- `index.php` - Entry point / basic status check
- `backend/config.php` - Database connection settings (host, database name, username, password)
- `backend/db.php` - Handles the database connection logic
- `backend/api/` - Contains all the API endpoints:
  - `clients.php` - Manage client records
  - `freelancers.php` - Manage freelancer profiles
  - `projects.php` - Get all projects or create new ones
  - `project.php` - Handle single project details/updates
  - `skills.php` - List and manage skills
  - `reports.php` - Fetch report data
  - `stats.php` - Dashboard summary numbers and stats

## Setup & Running Locally

1. Copy the project folder into your local server directory (for example, `htdocs` if you are using XAMPP).
2. Open `backend/config.php` and update the database credentials to match your local setup.
3. Make sure your database server and Apache are running.
4. Open your browser or Postman and test the endpoints, e.g.:
   - `http://localhost/<your-folder-name>/backend/api/projects.php`
   - `http://localhost/<your-folder-name>/backend/api/clients.php`

## Notes

- All API files return JSON responses.
- If you get a database connection error, double-check the credentials in `backend/config.php` and make sure the database tables are imported properly.