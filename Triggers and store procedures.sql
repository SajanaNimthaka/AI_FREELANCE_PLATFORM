-- 6. TRIGGERS

USE ai_freelance_platform;
GO

-- Trigger 1: After Assignment insert -> update Project status + accept/reject proposals
CREATE OR ALTER TRIGGER trg_after_assignment_insert
ON Assignment
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;

    -- Update project status to 'Assigned'
    UPDATE p
    SET status = N'Assigned',
        updated_at = SYSDATETIME()
    FROM Project p
    INNER JOIN inserted i ON p.project_id = i.project_id;

    -- Mark the winning proposal as Accepted
    UPDATE pr
    SET status = N'Accepted',
        reviewed_at = SYSDATETIME()
    FROM Proposal pr
    INNER JOIN inserted i ON pr.proposal_id = i.proposal_id
    WHERE i.proposal_id IS NOT NULL;

    -- Reject all other proposals for the same project
    UPDATE pr
    SET status = N'Rejected',
        reviewed_at = SYSDATETIME()
    FROM Proposal pr
    INNER JOIN inserted i ON pr.project_id = i.project_id
    WHERE pr.proposal_id <> i.proposal_id
      AND pr.status IN (N'Submitted', N'Under Review')
      AND i.proposal_id IS NOT NULL;
END;
GO

-- Trigger 2: After Payment insert (Completed) -> auto-complete Assignment/Project when fully paid
CREATE OR ALTER TRIGGER trg_after_payment_insert
ON Payment
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @assignment_id INT;
    DECLARE @total_paid DECIMAL(12,2);
    DECLARE @agreed DECIMAL(12,2);
    DECLARE @proj_id INT;

    -- Process only Completed payments
    DECLARE payment_cursor CURSOR LOCAL FAST_FORWARD FOR
        SELECT assignment_id FROM inserted WHERE status = N'Completed';

    OPEN payment_cursor;
    FETCH NEXT FROM payment_cursor INTO @assignment_id;

    WHILE @@FETCH_STATUS = 0
    BEGIN
        SELECT @total_paid = COALESCE(SUM(amount), 0)
        FROM Payment
        WHERE assignment_id = @assignment_id AND status = N'Completed';

        SELECT @agreed = agreed_amount, @proj_id = project_id
        FROM Assignment
        WHERE assignment_id = @assignment_id;

        IF @total_paid >= @agreed
        BEGIN
            UPDATE Assignment
            SET status = N'Completed',
                actual_end_date = CAST(SYSDATETIME() AS DATE)
            WHERE assignment_id = @assignment_id;

            UPDATE Project
            SET status = N'Completed',
                updated_at = SYSDATETIME()
            WHERE project_id = @proj_id;
        END

        FETCH NEXT FROM payment_cursor INTO @assignment_id;
    END

    CLOSE payment_cursor;
    DEALLOCATE payment_cursor;
END;
GO

-- 7. STORED PROCEDURES

-- Procedure 1: Create / Register a new Project
CREATE OR ALTER PROCEDURE sp_create_project
    @client_id          INT,
    @title              NVARCHAR(200),
    @description        NVARCHAR(MAX),
    @budget_min         DECIMAL(12,2) = NULL,
    @budget_max         DECIMAL(12,2) = NULL,
    @deadline           DATE = NULL,
    @priority           NVARCHAR(20) = N'Medium',
    @estimated_hours    INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        BEGIN TRANSACTION;

        INSERT INTO Project (client_id, title, description, budget_min, budget_max, deadline, priority, estimated_hours)
        VALUES (@client_id, @title, @description, @budget_min, @budget_max, @deadline, @priority, @estimated_hours);

        SELECT SCOPE_IDENTITY() AS new_project_id;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO

-- Procedure 2: Find freelancers who have a required skill (and are available)
CREATE OR ALTER PROCEDURE sp_find_freelancers_by_skill
    @skill_name         NVARCHAR(100),
    @min_proficiency    NVARCHAR(20) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        f.freelancer_id,
        f.full_name,
        f.email,
        f.hourly_rate,
        f.experience_years,
        f.location,
        fs.proficiency,
        fs.years_experience AS skill_years,
        dbo.fn_freelancer_avg_rating(f.freelancer_id) AS avg_rating
    FROM Freelancer f
    INNER JOIN FreelancerSkill fs ON f.freelancer_id = fs.freelancer_id
    INNER JOIN AISkill s ON fs.skill_id = s.skill_id
    WHERE s.skill_name = @skill_name
      AND f.status = N'Active'
      AND f.availability = N'Available'
      AND (
            @min_proficiency IS NULL
            OR CASE fs.proficiency
                   WHEN N'Beginner' THEN 1
                   WHEN N'Intermediate' THEN 2
                   WHEN N'Advanced' THEN 3
                   WHEN N'Expert' THEN 4
               END
               >=
               CASE @min_proficiency
                   WHEN N'Beginner' THEN 1
                   WHEN N'Intermediate' THEN 2
                   WHEN N'Advanced' THEN 3
                   WHEN N'Expert' THEN 4
               END
          )
    ORDER BY
        CASE fs.proficiency
            WHEN N'Expert' THEN 1
            WHEN N'Advanced' THEN 2
            WHEN N'Intermediate' THEN 3
            WHEN N'Beginner' THEN 4
        END,
        f.hourly_rate ASC;
END;
GO

-- Procedure 3: Payment / Revenue report for a date range
CREATE OR ALTER PROCEDURE sp_payment_revenue_report
    @start_date DATE,
    @end_date   DATE
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        CAST(payment_date AS DATE) AS payment_day,
        COUNT(*) AS num_payments,
        SUM(amount) AS total_amount,
        SUM(CASE WHEN status = N'Completed' THEN amount ELSE 0 END) AS completed_amount,
        SUM(CASE WHEN status = N'Pending' THEN amount ELSE 0 END) AS pending_amount
    FROM Payment
    WHERE CAST(payment_date AS DATE) BETWEEN @start_date AND @end_date
    GROUP BY CAST(payment_date AS DATE)
    ORDER BY payment_day;
END;
GO

-- Procedure 4: Assign a freelancer to a project
-- (creates Assignment; the trigger handles Project + Proposal status updates)
CREATE OR ALTER PROCEDURE sp_assign_freelancer
    @project_id         INT,
    @freelancer_id      INT,
    @proposal_id        INT = NULL,
    @agreed_amount      DECIMAL(12,2),
    @start_date         DATE = NULL,
    @expected_end_date  DATE = NULL
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        BEGIN TRANSACTION;

        INSERT INTO Assignment (project_id, freelancer_id, proposal_id, agreed_amount, start_date, expected_end_date)
        VALUES (@project_id, @freelancer_id, @proposal_id, @agreed_amount, @start_date, @expected_end_date);

        SELECT 'Assignment created successfully' AS message, SCOPE_IDENTITY() AS assignment_id;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO