Use ai_freelance_platform;

-- 5. VIEWS
-- View 1: Freelancer Project Summary
CREATE OR ALTER VIEW dbo.vw_freelancer_summary
AS
SELECT
    f.freelancer_id,
    f.full_name,
    f.email,
    f.hourly_rate,
    f.availability,
    f.experience_years,
    COUNT(DISTINCT a.assignment_id) AS total_projects,
    COUNT(DISTINCT CASE WHEN a.status = N'Completed' THEN a.assignment_id END) AS completed_projects,
    COALESCE(SUM(CASE WHEN p.status = N'Completed' THEN p.amount ELSE 0 END), 0) AS total_earnings,
    dbo.fn_freelancer_avg_rating(f.freelancer_id) AS avg_rating
FROM Freelancer f
LEFT JOIN Assignment a ON f.freelancer_id = a.freelancer_id
LEFT JOIN Payment p ON a.assignment_id = p.assignment_id
GROUP BY f.freelancer_id, f.full_name, f.email, f.hourly_rate, f.availability, f.experience_years;
GO

-- View 2: Client Project Summary
CREATE OR ALTER VIEW dbo.vw_client_project_summary
AS
SELECT
    c.client_id,
    c.organization_name,
    c.contact_name,
    COUNT(DISTINCT pr.project_id) AS total_projects,
    COUNT(DISTINCT CASE WHEN pr.status = N'Open' THEN pr.project_id END) AS open_projects,
    COUNT(DISTINCT CASE WHEN pr.status IN (N'Assigned', N'In Progress') THEN pr.project_id END) AS active_projects,
    COUNT(DISTINCT CASE WHEN pr.status = N'Completed' THEN pr.project_id END) AS completed_projects,
    COALESCE(SUM(a.agreed_amount), 0) AS total_spend
FROM Client c
LEFT JOIN Project pr ON c.client_id = pr.client_id
LEFT JOIN Assignment a ON pr.project_id = a.project_id
GROUP BY c.client_id, c.organization_name, c.contact_name;
GO

-- View 3: Project Payment Summary
CREATE OR ALTER VIEW dbo.vw_project_payment_summary
AS
SELECT
    pr.project_id,
    pr.title,
    c.organization_name AS client,
    f.full_name AS freelancer,
    a.agreed_amount,
    COALESCE(SUM(CASE WHEN py.status = N'Completed' THEN py.amount ELSE 0 END), 0) AS amount_paid,
    dbo.fn_remaining_payment(a.assignment_id) AS amount_remaining,
    a.status AS assignment_status,
    pr.status AS project_status
FROM Project pr
INNER JOIN Client c ON pr.client_id = c.client_id
LEFT JOIN Assignment a ON pr.project_id = a.project_id
LEFT JOIN Freelancer f ON a.freelancer_id = f.freelancer_id
LEFT JOIN Payment py ON a.assignment_id = py.assignment_id
GROUP BY pr.project_id, pr.title, c.organization_name, f.full_name,
         a.agreed_amount, a.assignment_id, a.status, pr.status;
GO

-- View 4: AI Skill Demand
CREATE OR ALTER VIEW dbo.vw_skill_demand
AS
SELECT
    s.skill_id,
    s.skill_name,
    s.category,
    COUNT(DISTINCT ps.project_id) AS projects_requiring,
    COUNT(DISTINCT fs.freelancer_id) AS freelancers_with_skill
FROM AISkill s
LEFT JOIN ProjectSkill ps ON s.skill_id = ps.skill_id
LEFT JOIN FreelancerSkill fs ON s.skill_id = fs.skill_id
GROUP BY s.skill_id, s.skill_name, s.category;
GO