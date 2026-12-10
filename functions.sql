Use ai_freelance_platform;

-- 4. USER-DEFINED FUNCTIONS
-- Function 1: Average rating for a freelancer (from client reviews)
CREATE OR ALTER FUNCTION dbo.fn_freelancer_avg_rating (@freelancer_id INT)
RETURNS DECIMAL(3,2)
AS
BEGIN
    DECLARE @avg_rating DECIMAL(3,2);

    SELECT @avg_rating = ROUND(AVG(CAST(r.rating AS DECIMAL(5,2))), 2)
    FROM Review r
    INNER JOIN Assignment a ON r.assignment_id = a.assignment_id
    WHERE a.freelancer_id = @freelancer_id
      AND r.reviewer_type = N'Client';

    RETURN COALESCE(@avg_rating, 0.00);
END;
GO

-- Function 2: Remaining amount to be paid for an assignment
CREATE OR ALTER FUNCTION dbo.fn_remaining_payment (@assignment_id INT)
RETURNS DECIMAL(12,2)
AS
BEGIN
    DECLARE @agreed DECIMAL(12,2);
    DECLARE @paid   DECIMAL(12,2);

    SELECT @agreed = agreed_amount
    FROM Assignment
    WHERE assignment_id = @assignment_id;

    SELECT @paid = COALESCE(SUM(amount), 0)
    FROM Payment
    WHERE assignment_id = @assignment_id
      AND status = N'Completed';

    RETURN CASE WHEN (@agreed - @paid) > 0 THEN (@agreed - @paid) ELSE 0 END;
END;
GO
