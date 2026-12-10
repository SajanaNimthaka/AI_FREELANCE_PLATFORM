-- ============================================================
-- PUSL2019 - AI Projects and Services Freelancing Platform
-- SQLite version of the schema (used by the PHP demo when
-- backend/config.php has 'driver' => 'sqlite').
-- The main, graded design is FULL_schema_sqlserver.sql (SQL Server).
-- This file has the same 13 tables, indexes, views and triggers.
-- UDFs and stored procedures do not exist in SQLite; the views below
-- use sub-queries that do the same calculations.
-- ============================================================
PRAGMA foreign_keys = ON;

CREATE TABLE Client (
    client_id INTEGER PRIMARY KEY AUTOINCREMENT,
    organization_name TEXT NOT NULL,
    contact_name TEXT NOT NULL,
    email TEXT NOT NULL UNIQUE,
    password_hash TEXT NOT NULL,
    phone TEXT,
    industry TEXT,
    company_size TEXT NOT NULL DEFAULT 'SME' CHECK (company_size IN ('Startup','SME','Enterprise','Individual')),
    status TEXT NOT NULL DEFAULT 'Active' CHECK (status IN ('Active','Suspended','Pending')),
    created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT chk_client_email CHECK (email LIKE '%@%.%')
);
CREATE TABLE Freelancer (
    freelancer_id INTEGER PRIMARY KEY AUTOINCREMENT,
    full_name TEXT NOT NULL,
    email TEXT NOT NULL UNIQUE,
    password_hash TEXT NOT NULL,
    phone TEXT,
    bio TEXT,
    experience_years NUMERIC NOT NULL DEFAULT 0,
    hourly_rate NUMERIC NOT NULL DEFAULT 0,
    location TEXT,
    availability TEXT NOT NULL DEFAULT 'Available' CHECK (availability IN ('Available','Busy','Not Available')),
    status TEXT NOT NULL DEFAULT 'Active' CHECK (status IN ('Active','Suspended','Pending')),
    created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT chk_freelancer_email CHECK (email LIKE '%@%.%'),
    CONSTRAINT chk_hourly_rate CHECK (hourly_rate >= 0),
    CONSTRAINT chk_experience CHECK (experience_years >= 0)
);
CREATE TABLE AISkill (
    skill_id INTEGER PRIMARY KEY AUTOINCREMENT,
    skill_name TEXT NOT NULL UNIQUE,
    category TEXT NOT NULL,
    description TEXT,
    created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE TABLE AIService (
    service_id INTEGER PRIMARY KEY AUTOINCREMENT,
    service_name TEXT NOT NULL UNIQUE,
    description TEXT,
    typical_duration_days INTEGER,
    base_price NUMERIC,
    created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE TABLE FreelancerSkill (
    freelancer_id INTEGER NOT NULL,
    skill_id INTEGER NOT NULL,
    proficiency TEXT NOT NULL DEFAULT 'Intermediate' CHECK (proficiency IN ('Beginner','Intermediate','Advanced','Expert')),
    years_experience NUMERIC NOT NULL DEFAULT 0,
    PRIMARY KEY (freelancer_id, skill_id),
    FOREIGN KEY (freelancer_id) REFERENCES Freelancer(freelancer_id) ON DELETE CASCADE,
    FOREIGN KEY (skill_id) REFERENCES AISkill(skill_id) ON DELETE CASCADE
);
CREATE TABLE FreelancerService (
    freelancer_id INTEGER NOT NULL,
    service_id INTEGER NOT NULL,
    custom_rate NUMERIC,
    PRIMARY KEY (freelancer_id, service_id),
    FOREIGN KEY (freelancer_id) REFERENCES Freelancer(freelancer_id) ON DELETE CASCADE,
    FOREIGN KEY (service_id) REFERENCES AIService(service_id) ON DELETE CASCADE
);
CREATE TABLE Project (
    project_id INTEGER PRIMARY KEY AUTOINCREMENT,
    client_id INTEGER NOT NULL,
    title TEXT NOT NULL,
    description TEXT NOT NULL,
    budget_min NUMERIC,
    budget_max NUMERIC,
    deadline TEXT,
    status TEXT NOT NULL DEFAULT 'Open' CHECK (status IN ('Open','Under Review','Assigned','In Progress','Completed','Cancelled')),
    priority TEXT NOT NULL DEFAULT 'Medium' CHECK (priority IN ('Low','Medium','High','Urgent')),
    estimated_hours INTEGER,
    created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (client_id) REFERENCES Client(client_id) ON DELETE CASCADE,
    CONSTRAINT chk_budget CHECK (budget_min IS NULL OR budget_max IS NULL OR budget_min <= budget_max)
);
CREATE TABLE ProjectSkill (
    project_id INTEGER NOT NULL,
    skill_id INTEGER NOT NULL,
    importance TEXT NOT NULL DEFAULT 'Required' CHECK (importance IN ('Nice to have','Required','Critical')),
    PRIMARY KEY (project_id, skill_id),
    FOREIGN KEY (project_id) REFERENCES Project(project_id) ON DELETE CASCADE,
    FOREIGN KEY (skill_id) REFERENCES AISkill(skill_id) ON DELETE CASCADE
);
CREATE TABLE Proposal (
    proposal_id INTEGER PRIMARY KEY AUTOINCREMENT,
    project_id INTEGER NOT NULL,
    freelancer_id INTEGER NOT NULL,
    proposed_amount NUMERIC NOT NULL,
    cover_letter TEXT,
    estimated_days INTEGER,
    status TEXT NOT NULL DEFAULT 'Submitted' CHECK (status IN ('Submitted','Under Review','Accepted','Rejected','Withdrawn')),
    submitted_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
    reviewed_at TEXT,
    FOREIGN KEY (project_id) REFERENCES Project(project_id) ON DELETE CASCADE,
    FOREIGN KEY (freelancer_id) REFERENCES Freelancer(freelancer_id) ON DELETE CASCADE,
    CONSTRAINT chk_proposed_amount CHECK (proposed_amount > 0),
    CONSTRAINT uq_project_freelancer UNIQUE (project_id, freelancer_id)
);
CREATE TABLE Assignment (
    assignment_id INTEGER PRIMARY KEY AUTOINCREMENT,
    project_id INTEGER NOT NULL UNIQUE,
    freelancer_id INTEGER NOT NULL,
    proposal_id INTEGER,
    agreed_amount NUMERIC NOT NULL,
    start_date TEXT,
    expected_end_date TEXT,
    actual_end_date TEXT,
    status TEXT NOT NULL DEFAULT 'Active' CHECK (status IN ('Active','On Hold','Completed','Terminated')),
    assigned_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (project_id) REFERENCES Project(project_id) ON DELETE CASCADE,
    FOREIGN KEY (freelancer_id) REFERENCES Freelancer(freelancer_id),
    FOREIGN KEY (proposal_id) REFERENCES Proposal(proposal_id),
    CONSTRAINT chk_agreed_amount CHECK (agreed_amount > 0)
);
CREATE TABLE Payment (
    payment_id INTEGER PRIMARY KEY AUTOINCREMENT,
    assignment_id INTEGER NOT NULL,
    amount NUMERIC NOT NULL,
    payment_date TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
    payment_method TEXT NOT NULL DEFAULT 'Bank Transfer' CHECK (payment_method IN ('Bank Transfer','PayPal','Credit Card','Stripe','Other')),
    status TEXT NOT NULL DEFAULT 'Pending' CHECK (status IN ('Pending','Completed','Failed','Refunded')),
    transaction_ref TEXT,
    notes TEXT,
    FOREIGN KEY (assignment_id) REFERENCES Assignment(assignment_id) ON DELETE CASCADE,
    CONSTRAINT chk_payment_amount CHECK (amount > 0)
);
CREATE TABLE Review (
    review_id INTEGER PRIMARY KEY AUTOINCREMENT,
    assignment_id INTEGER NOT NULL,
    reviewer_type TEXT NOT NULL CHECK (reviewer_type IN ('Client','Freelancer')),
    rating INTEGER NOT NULL,
    comment TEXT,
    created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (assignment_id) REFERENCES Assignment(assignment_id) ON DELETE CASCADE,
    CONSTRAINT chk_rating CHECK (rating BETWEEN 1 AND 5),
    CONSTRAINT uq_assignment_reviewer UNIQUE (assignment_id, reviewer_type)
);
CREATE TABLE Admin (
    admin_id INTEGER PRIMARY KEY AUTOINCREMENT,
    full_name TEXT NOT NULL,
    email TEXT NOT NULL UNIQUE,
    password_hash TEXT NOT NULL,
    role TEXT NOT NULL DEFAULT 'Admin' CHECK (role IN ('Admin','Manager','Support')),
    status TEXT NOT NULL DEFAULT 'Active' CHECK (status IN ('Active','Inactive')),
    created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_project_status ON Project(status);
CREATE INDEX idx_project_client ON Project(client_id);
CREATE INDEX idx_proposal_status ON Proposal(status);
CREATE INDEX idx_proposal_freelancer ON Proposal(freelancer_id);
CREATE INDEX idx_assignment_freelancer ON Assignment(freelancer_id);
CREATE INDEX idx_payment_status ON Payment(status);
CREATE INDEX idx_freelancer_availability ON Freelancer(availability, status);
CREATE INDEX idx_skill_category ON AISkill(category);

-- @@DATA@@

-- Views (same names and columns as SQL Server; sub-queries replace the UDFs)
CREATE VIEW vw_freelancer_summary AS
SELECT f.freelancer_id, f.full_name, f.email, f.hourly_rate, f.availability, f.experience_years,
       COUNT(DISTINCT a.assignment_id) AS total_projects,
       COUNT(DISTINCT CASE WHEN a.status = 'Completed' THEN a.assignment_id END) AS completed_projects,
       COALESCE(SUM(CASE WHEN p.status = 'Completed' THEN p.amount ELSE 0 END), 0) AS total_earnings,
       COALESCE((SELECT ROUND(AVG(r.rating), 2) FROM Review r
                 JOIN Assignment a2 ON r.assignment_id = a2.assignment_id
                 WHERE a2.freelancer_id = f.freelancer_id AND r.reviewer_type = 'Client'), 0) AS avg_rating
FROM Freelancer f
LEFT JOIN Assignment a ON f.freelancer_id = a.freelancer_id
LEFT JOIN Payment p ON a.assignment_id = p.assignment_id
GROUP BY f.freelancer_id, f.full_name, f.email, f.hourly_rate, f.availability, f.experience_years;

CREATE VIEW vw_client_project_summary AS
SELECT c.client_id, c.organization_name, c.contact_name,
       COUNT(DISTINCT pr.project_id) AS total_projects,
       COUNT(DISTINCT CASE WHEN pr.status = 'Open' THEN pr.project_id END) AS open_projects,
       COUNT(DISTINCT CASE WHEN pr.status IN ('Assigned','In Progress') THEN pr.project_id END) AS active_projects,
       COUNT(DISTINCT CASE WHEN pr.status = 'Completed' THEN pr.project_id END) AS completed_projects,
       COALESCE(SUM(a.agreed_amount), 0) AS total_spend
FROM Client c
LEFT JOIN Project pr ON c.client_id = pr.client_id
LEFT JOIN Assignment a ON pr.project_id = a.project_id
GROUP BY c.client_id, c.organization_name, c.contact_name;

CREATE VIEW vw_project_payment_summary AS
SELECT pr.project_id, pr.title, c.organization_name AS client, f.full_name AS freelancer,
       a.agreed_amount,
       COALESCE(SUM(CASE WHEN py.status = 'Completed' THEN py.amount ELSE 0 END), 0) AS amount_paid,
       CASE WHEN a.agreed_amount IS NULL THEN NULL
            WHEN a.agreed_amount - COALESCE(SUM(CASE WHEN py.status = 'Completed' THEN py.amount ELSE 0 END), 0) > 0
                 THEN a.agreed_amount - COALESCE(SUM(CASE WHEN py.status = 'Completed' THEN py.amount ELSE 0 END), 0)
            ELSE 0 END AS amount_remaining,
       a.status AS assignment_status, pr.status AS project_status
FROM Project pr
JOIN Client c ON pr.client_id = c.client_id
LEFT JOIN Assignment a ON pr.project_id = a.project_id
LEFT JOIN Freelancer f ON a.freelancer_id = f.freelancer_id
LEFT JOIN Payment py ON a.assignment_id = py.assignment_id
GROUP BY pr.project_id, pr.title, c.organization_name, f.full_name, a.agreed_amount, a.assignment_id, a.status, pr.status;

CREATE VIEW vw_skill_demand AS
SELECT s.skill_id, s.skill_name, s.category,
       (SELECT COUNT(DISTINCT ps.project_id) FROM ProjectSkill ps WHERE ps.skill_id = s.skill_id) AS projects_requiring,
       (SELECT COUNT(DISTINCT fs.freelancer_id) FROM FreelancerSkill fs WHERE fs.skill_id = s.skill_id) AS freelancers_with_skill
FROM AISkill s;

-- Triggers (same behaviour as the SQL Server triggers)
CREATE TRIGGER trg_after_assignment_insert AFTER INSERT ON Assignment
BEGIN
    UPDATE Project SET status = 'Assigned', updated_at = CURRENT_TIMESTAMP WHERE project_id = NEW.project_id;
    UPDATE Proposal SET status = 'Accepted', reviewed_at = CURRENT_TIMESTAMP
        WHERE NEW.proposal_id IS NOT NULL AND proposal_id = NEW.proposal_id;
    UPDATE Proposal SET status = 'Rejected', reviewed_at = CURRENT_TIMESTAMP
        WHERE NEW.proposal_id IS NOT NULL AND project_id = NEW.project_id
          AND proposal_id <> NEW.proposal_id AND status IN ('Submitted','Under Review');
END;

CREATE TRIGGER trg_after_payment_insert AFTER INSERT ON Payment
WHEN NEW.status = 'Completed'
BEGIN
    UPDATE Assignment SET status = 'Completed', actual_end_date = DATE('now')
        WHERE assignment_id = NEW.assignment_id
          AND (SELECT COALESCE(SUM(amount),0) FROM Payment WHERE assignment_id = NEW.assignment_id AND status = 'Completed') >= agreed_amount;
    UPDATE Project SET status = 'Completed', updated_at = CURRENT_TIMESTAMP
        WHERE project_id = (SELECT project_id FROM Assignment WHERE assignment_id = NEW.assignment_id)
          AND (SELECT COALESCE(SUM(amount),0) FROM Payment WHERE assignment_id = NEW.assignment_id AND status = 'Completed')
              >= (SELECT agreed_amount FROM Assignment WHERE assignment_id = NEW.assignment_id);
END;
