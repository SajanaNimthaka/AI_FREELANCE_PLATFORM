-- ============================================================
-- PUSL2019 - AI Projects and Services Freelancing Platform
-- Database Schema for Microsoft SQL Server (T-SQL)
-- Includes: Tables, Constraints, Indexes, Sample Data,
--           Triggers, Views, User-Defined Functions,
--           Stored Procedures
-- ============================================================

-- Create database (run this separately if needed)
-- CREATE DATABASE ai_freelance_platform;
-- GO
-- USE ai_freelance_platform;
-- GO

IF DB_ID('ai_freelance_platform') IS NOT NULL
BEGIN
    ALTER DATABASE ai_freelance_platform SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE ai_freelance_platform;
END
GO

CREATE DATABASE ai_freelance_platform;
GO

USE ai_freelance_platform;
GO

-- ============================================================
-- 1. CORE TABLES
-- ============================================================

-- Clients / Organizations
CREATE TABLE Client (
    client_id           INT IDENTITY(1,1) PRIMARY KEY,
    organization_name   NVARCHAR(150) NOT NULL,
    contact_name        NVARCHAR(100) NOT NULL,
    email               NVARCHAR(150) NOT NULL UNIQUE,
    password_hash       NVARCHAR(255) NOT NULL,
    phone               NVARCHAR(30) NULL,
    industry            NVARCHAR(100) NULL,
    company_size        NVARCHAR(20) NOT NULL DEFAULT 'SME'
        CHECK (company_size IN ('Startup','SME','Enterprise','Individual')),
    status              NVARCHAR(20) NOT NULL DEFAULT 'Active'
        CHECK (status IN ('Active','Suspended','Pending')),
    created_at          DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    updated_at          DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    CONSTRAINT chk_client_email CHECK (email LIKE '%@%.%')
);
GO

-- Freelancers
CREATE TABLE Freelancer (
    freelancer_id       INT IDENTITY(1,1) PRIMARY KEY,
    full_name           NVARCHAR(100) NOT NULL,
    email               NVARCHAR(150) NOT NULL UNIQUE,
    password_hash       NVARCHAR(255) NOT NULL,
    phone               NVARCHAR(30) NULL,
    bio                 NVARCHAR(MAX) NULL,
    experience_years    DECIMAL(4,1) NOT NULL DEFAULT 0,
    hourly_rate         DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    location            NVARCHAR(100) NULL,
    availability        NVARCHAR(20) NOT NULL DEFAULT 'Available'
        CHECK (availability IN ('Available','Busy','Not Available')),
    status              NVARCHAR(20) NOT NULL DEFAULT 'Active'
        CHECK (status IN ('Active','Suspended','Pending')),
    created_at          DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    updated_at          DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    CONSTRAINT chk_freelancer_email CHECK (email LIKE '%@%.%'),
    CONSTRAINT chk_hourly_rate CHECK (hourly_rate >= 0),
    CONSTRAINT chk_experience CHECK (experience_years >= 0)
);
GO

-- AI Skills
CREATE TABLE AISkill (
    skill_id            INT IDENTITY(1,1) PRIMARY KEY,
    skill_name          NVARCHAR(100) NOT NULL UNIQUE,
    category            NVARCHAR(80) NOT NULL,
    description         NVARCHAR(MAX) NULL,
    created_at          DATETIME2 NOT NULL DEFAULT SYSDATETIME()
);
GO

-- AI Services
CREATE TABLE AIService (
    service_id          INT IDENTITY(1,1) PRIMARY KEY,
    service_name        NVARCHAR(120) NOT NULL UNIQUE,
    description         NVARCHAR(MAX) NULL,
    typical_duration_days INT NULL,
    base_price          DECIMAL(12,2) NULL,
    created_at          DATETIME2 NOT NULL DEFAULT SYSDATETIME()
);
GO

-- Many-to-Many: Freelancer ↔ Skills
CREATE TABLE FreelancerSkill (
    freelancer_id       INT NOT NULL,
    skill_id            INT NOT NULL,
    proficiency         NVARCHAR(20) NOT NULL DEFAULT 'Intermediate'
        CHECK (proficiency IN ('Beginner','Intermediate','Advanced','Expert')),
    years_experience    DECIMAL(4,1) NOT NULL DEFAULT 0,
    PRIMARY KEY (freelancer_id, skill_id),
    FOREIGN KEY (freelancer_id) REFERENCES Freelancer(freelancer_id) ON DELETE CASCADE,
    FOREIGN KEY (skill_id) REFERENCES AISkill(skill_id) ON DELETE CASCADE
);
GO

-- Many-to-Many: Freelancer ↔ Services
CREATE TABLE FreelancerService (
    freelancer_id       INT NOT NULL,
    service_id          INT NOT NULL,
    custom_rate         DECIMAL(10,2) NULL,
    PRIMARY KEY (freelancer_id, service_id),
    FOREIGN KEY (freelancer_id) REFERENCES Freelancer(freelancer_id) ON DELETE CASCADE,
    FOREIGN KEY (service_id) REFERENCES AIService(service_id) ON DELETE CASCADE
);
GO

-- Projects
CREATE TABLE Project (
    project_id          INT IDENTITY(1,1) PRIMARY KEY,
    client_id           INT NOT NULL,
    title               NVARCHAR(200) NOT NULL,
    description         NVARCHAR(MAX) NOT NULL,
    budget_min          DECIMAL(12,2) NULL,
    budget_max          DECIMAL(12,2) NULL,
    deadline            DATE NULL,
    status              NVARCHAR(20) NOT NULL DEFAULT 'Open'
        CHECK (status IN ('Open','Under Review','Assigned','In Progress','Completed','Cancelled')),
    priority            NVARCHAR(20) NOT NULL DEFAULT 'Medium'
        CHECK (priority IN ('Low','Medium','High','Urgent')),
    estimated_hours     INT NULL,
    created_at          DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    updated_at          DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    FOREIGN KEY (client_id) REFERENCES Client(client_id) ON DELETE CASCADE,
    CONSTRAINT chk_budget CHECK (budget_min IS NULL OR budget_max IS NULL OR budget_min <= budget_max)
);
GO

-- Required skills for a project
CREATE TABLE ProjectSkill (
    project_id          INT NOT NULL,
    skill_id            INT NOT NULL,
    importance          NVARCHAR(20) NOT NULL DEFAULT 'Required'
        CHECK (importance IN ('Nice to have','Required','Critical')),
    PRIMARY KEY (project_id, skill_id),
    FOREIGN KEY (project_id) REFERENCES Project(project_id) ON DELETE CASCADE,
    FOREIGN KEY (skill_id) REFERENCES AISkill(skill_id) ON DELETE CASCADE
);
GO

-- Proposals
CREATE TABLE Proposal (
    proposal_id         INT IDENTITY(1,1) PRIMARY KEY,
    project_id          INT NOT NULL,
    freelancer_id       INT NOT NULL,
    proposed_amount     DECIMAL(12,2) NOT NULL,
    cover_letter        NVARCHAR(MAX) NULL,
    estimated_days      INT NULL,
    status              NVARCHAR(20) NOT NULL DEFAULT 'Submitted'
        CHECK (status IN ('Submitted','Under Review','Accepted','Rejected','Withdrawn')),
    submitted_at        DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    reviewed_at         DATETIME2 NULL,
    FOREIGN KEY (project_id) REFERENCES Project(project_id) ON DELETE CASCADE,
    FOREIGN KEY (freelancer_id) REFERENCES Freelancer(freelancer_id) ON DELETE CASCADE,
    CONSTRAINT chk_proposed_amount CHECK (proposed_amount > 0),
    CONSTRAINT uq_project_freelancer UNIQUE (project_id, freelancer_id)
);
GO

-- Project Assignment
CREATE TABLE Assignment (
    assignment_id       INT IDENTITY(1,1) PRIMARY KEY,
    project_id          INT NOT NULL UNIQUE,          -- one active assignment per project
    freelancer_id       INT NOT NULL,
    proposal_id         INT NULL,
    agreed_amount       DECIMAL(12,2) NOT NULL,
    start_date          DATE NULL,
    expected_end_date   DATE NULL,
    actual_end_date     DATE NULL,
    status              NVARCHAR(20) NOT NULL DEFAULT 'Active'
        CHECK (status IN ('Active','On Hold','Completed','Terminated')),
    assigned_at         DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    FOREIGN KEY (project_id) REFERENCES Project(project_id) ON DELETE CASCADE,
    FOREIGN KEY (freelancer_id) REFERENCES Freelancer(freelancer_id),
    FOREIGN KEY (proposal_id) REFERENCES Proposal(proposal_id),
    CONSTRAINT chk_agreed_amount CHECK (agreed_amount > 0)
);
GO

-- Payments
CREATE TABLE Payment (
    payment_id          INT IDENTITY(1,1) PRIMARY KEY,
    assignment_id       INT NOT NULL,
    amount              DECIMAL(12,2) NOT NULL,
    payment_date        DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    payment_method      NVARCHAR(30) NOT NULL DEFAULT 'Bank Transfer'
        CHECK (payment_method IN ('Bank Transfer','PayPal','Credit Card','Stripe','Other')),
    status              NVARCHAR(20) NOT NULL DEFAULT 'Pending'
        CHECK (status IN ('Pending','Completed','Failed','Refunded')),
    transaction_ref     NVARCHAR(100) NULL,
    notes               NVARCHAR(MAX) NULL,
    FOREIGN KEY (assignment_id) REFERENCES Assignment(assignment_id) ON DELETE CASCADE,
    CONSTRAINT chk_payment_amount CHECK (amount > 0)
);
GO

-- Reviews
CREATE TABLE Review (
    review_id           INT IDENTITY(1,1) PRIMARY KEY,
    assignment_id       INT NOT NULL,
    reviewer_type       NVARCHAR(20) NOT NULL
        CHECK (reviewer_type IN ('Client','Freelancer')),
    rating              TINYINT NOT NULL,
    comment             NVARCHAR(MAX) NULL,
    created_at          DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    FOREIGN KEY (assignment_id) REFERENCES Assignment(assignment_id) ON DELETE CASCADE,
    CONSTRAINT chk_rating CHECK (rating BETWEEN 1 AND 5),
    CONSTRAINT uq_assignment_reviewer UNIQUE (assignment_id, reviewer_type)
);
GO

-- Admin / Platform staff
CREATE TABLE Admin (
    admin_id            INT IDENTITY(1,1) PRIMARY KEY,
    full_name           NVARCHAR(100) NOT NULL,
    email               NVARCHAR(150) NOT NULL UNIQUE,
    password_hash       NVARCHAR(255) NOT NULL,
    role                NVARCHAR(20) NOT NULL DEFAULT 'Admin'
        CHECK (role IN ('Admin','Manager','Support')),
    status              NVARCHAR(20) NOT NULL DEFAULT 'Active'
        CHECK (status IN ('Active','Inactive')),
    created_at          DATETIME2 NOT NULL DEFAULT SYSDATETIME()
);
GO

-- ============================================================
-- 2. INDEXES
-- ============================================================
CREATE INDEX idx_project_status ON Project(status);
CREATE INDEX idx_project_client ON Project(client_id);
CREATE INDEX idx_proposal_status ON Proposal(status);
CREATE INDEX idx_proposal_freelancer ON Proposal(freelancer_id);
CREATE INDEX idx_assignment_freelancer ON Assignment(freelancer_id);
CREATE INDEX idx_payment_status ON Payment(status);
CREATE INDEX idx_freelancer_availability ON Freelancer(availability, status);
CREATE INDEX idx_skill_category ON AISkill(category);
GO

-- ============================================================
-- 3. SAMPLE DATA
-- ============================================================

-- AI Skills
INSERT INTO AISkill (skill_name, category, description) VALUES
(N'Machine Learning', N'Machine Learning', N'Supervised and unsupervised learning algorithms'),
(N'Deep Learning', N'Machine Learning', N'Neural networks, CNNs, RNNs, Transformers'),
(N'Natural Language Processing', N'NLP', N'Text processing, sentiment analysis, LLMs'),
(N'Computer Vision', N'Computer Vision', N'Image classification, object detection, segmentation'),
(N'Generative AI', N'Generative AI', N'GANs, Diffusion models, LLMs for content generation'),
(N'Data Analytics', N'Data Science', N'Statistical analysis, visualization, BI'),
(N'Reinforcement Learning', N'Machine Learning', N'Q-learning, policy gradients, RLHF'),
(N'MLOps', N'Engineering', N'Model deployment, monitoring, CI/CD for ML'),
(N'Speech Recognition', N'NLP', N'ASR, TTS, voice interfaces'),
(N'Recommendation Systems', N'Machine Learning', N'Collaborative filtering, content-based recommenders'),
(N'Time Series Forecasting', N'Data Science', N'ARIMA, LSTM forecasting, demand prediction'),
(N'Prompt Engineering', N'Generative AI', N'Designing effective prompts for LLMs');
GO

-- AI Services
INSERT INTO AIService (service_name, description, typical_duration_days, base_price) VALUES
(N'Custom ML Model Development', N'End-to-end development of machine learning models', 30, 5000.00),
(N'NLP Chatbot Development', N'Conversational AI chatbot using LLMs', 21, 3500.00),
(N'Computer Vision System', N'Object detection / image analysis system', 25, 4500.00),
(N'Data Analysis & Insights', N'Exploratory data analysis and business insights', 14, 2000.00),
(N'Generative AI Content System', N'Custom content generation pipelines', 20, 4000.00),
(N'ML Model Deployment & MLOps', N'Production deployment and monitoring', 15, 3000.00),
(N'AI Strategy Consulting', N'Roadmap and architecture for AI adoption', 10, 2500.00),
(N'Fine-tuning LLMs', N'Domain-specific fine-tuning of large language models', 18, 5500.00),
(N'Recommendation Engine', N'Personalized recommendation system', 22, 3800.00),
(N'Speech & Voice AI', N'Custom speech recognition or synthesis solutions', 28, 4200.00);
GO

-- Clients
INSERT INTO Client (organization_name, contact_name, email, password_hash, phone, industry, company_size) VALUES
(N'TechNova Solutions', N'Sarah Johnson', N'sarah@technova.com', N'$2b$12$examplehash1', N'+1-555-0101', N'Software', N'SME'),
(N'HealthAI Labs', N'Dr. Michael Chen', N'mchen@healthai.org', N'$2b$12$examplehash2', N'+1-555-0102', N'Healthcare', N'Startup'),
(N'FinServe Global', N'Emma Williams', N'ewilliams@finserve.com', N'$2b$12$examplehash3', N'+1-555-0103', N'Finance', N'Enterprise'),
(N'EduSmart Platforms', N'James Brown', N'jbrown@edusmart.edu', N'$2b$12$examplehash4', N'+1-555-0104', N'Education', N'SME'),
(N'RetailVision Inc', N'Olivia Martinez', N'omartinez@retailvision.com', N'$2b$12$examplehash5', N'+1-555-0105', N'Retail', N'Enterprise'),
(N'AgriTech Dynamics', N'Liam Anderson', N'landerson@agritech.io', N'$2b$12$examplehash6', N'+1-555-0106', N'Agriculture', N'Startup'),
(N'SecureNet Systems', N'Sophia Taylor', N'staylor@securenet.com', N'$2b$12$examplehash7', N'+1-555-0107', N'Cybersecurity', N'SME'),
(N'MediaGen Studios', N'Noah Harris', N'nharris@mediagen.tv', N'$2b$12$examplehash8', N'+1-555-0108', N'Media', N'SME'),
(N'LogiFlow Analytics', N'Ava Clark', N'aclark@logiflow.com', N'$2b$12$examplehash9', N'+1-555-0109', N'Logistics', N'Enterprise'),
(N'GreenEnergy AI', N'William Lewis', N'wlewis@greenenergy.ai', N'$2b$12$examplehash10', N'+1-555-0110', N'Energy', N'Startup'),
(N'UrbanMobility Corp', N'Isabella Walker', N'iwalker@urbanmobility.com', N'$2b$12$examplehash11', N'Transport', N'Enterprise');
GO

-- Freelancers
INSERT INTO Freelancer (full_name, email, password_hash, phone, bio, experience_years, hourly_rate, location, availability) VALUES
(N'Alex Rivera', N'alex.rivera@email.com', N'$2b$12$fh1', N'+1-555-1001', N'ML engineer specializing in deep learning and computer vision.', 6.5, 85.00, N'San Francisco, USA', N'Available'),
(N'Priya Sharma', N'priya.sharma@email.com', N'$2b$12$fh2', N'+1-555-1002', N'NLP expert with experience in LLMs and chatbots.', 5.0, 75.00, N'Bangalore, India', N'Available'),
(N'Marcus Lee', N'marcus.lee@email.com', N'$2b$12$fh3', N'+1-555-1003', N'Full-stack AI developer focused on generative models.', 4.5, 70.00, N'Toronto, Canada', N'Busy'),
(N'Elena Petrova', N'elena.petrova@email.com', N'$2b$12$fh4', N'+1-555-1004', N'Data scientist and MLOps specialist.', 7.0, 90.00, N'Berlin, Germany', N'Available'),
(N'Jamal Washington', N'jamal.w@email.com', N'$2b$12$fh5', N'+1-555-1005', N'Computer vision researcher turned consultant.', 8.0, 95.00, N'New York, USA', N'Available'),
(N'Yuki Tanaka', N'yuki.tanaka@email.com', N'$2b$12$fh6', N'+1-555-1006', N'Speech recognition and multimodal AI.', 5.5, 80.00, N'Tokyo, Japan', N'Not Available'),
(N'Sofia Rossi', N'sofia.rossi@email.com', N'$2b$12$fh7', N'+1-555-1007', N'Recommendation systems and personalization.', 4.0, 65.00, N'Milan, Italy', N'Available'),
(N'David Kim', N'david.kim@email.com', N'$2b$12$fh8', N'+1-555-1008', N'Reinforcement learning and autonomous systems.', 6.0, 88.00, N'Seoul, South Korea', N'Busy'),
(N'Aisha Patel', N'aisha.patel@email.com', N'$2b$12$fh9', N'+1-555-1009', N'Generative AI and creative applications.', 3.5, 60.00, N'London, UK', N'Available'),
(N'Carlos Mendes', N'carlos.m@email.com', N'$2b$12$fh10', N'+1-555-1010', N'Time-series forecasting and predictive analytics.', 5.0, 72.00, N'São Paulo, Brazil', N'Available'),
(N'Hannah Müller', N'hannah.m@email.com', N'$2b$12$fh11', N'+1-555-1011', N'AI strategy and enterprise deployment.', 9.0, 110.00, N'Munich, Germany', N'Available'),
(N'Omar Hassan', N'omar.hassan@email.com', N'$2b$12$fh12', N'+1-555-1012', N'Prompt engineering and LLM fine-tuning.', 3.0, 55.00, N'Dubai, UAE', N'Available');
GO

-- Freelancer Skills
INSERT INTO FreelancerSkill (freelancer_id, skill_id, proficiency, years_experience) VALUES
(1,1,N'Expert',6.0),(1,2,N'Advanced',5.0),(1,4,N'Expert',6.5),
(2,3,N'Expert',5.0),(2,5,N'Advanced',3.5),(2,9,N'Intermediate',2.0),
(3,5,N'Expert',4.0),(3,2,N'Advanced',3.5),(3,1,N'Intermediate',2.0),
(4,6,N'Expert',7.0),(4,8,N'Expert',6.0),(4,1,N'Advanced',5.0),
(5,4,N'Expert',8.0),(5,2,N'Advanced',6.0),(5,1,N'Advanced',5.5),
(6,9,N'Expert',5.0),(6,3,N'Advanced',4.0),
(7,10,N'Expert',4.0),(7,1,N'Advanced',3.5),
(8,7,N'Expert',6.0),(8,1,N'Advanced',5.0),
(9,5,N'Expert',3.5),(9,12,N'Expert',3.0),
(10,11,N'Expert',5.0),(10,6,N'Advanced',4.5),
(11,8,N'Expert',8.0),(11,1,N'Advanced',7.0),(11,6,N'Advanced',6.0),
(12,12,N'Expert',3.0),(12,5,N'Advanced',2.5),(12,3,N'Intermediate',2.0);
GO

-- Freelancer Services
INSERT INTO FreelancerService (freelancer_id, service_id, custom_rate) VALUES
(1,1,5500),(1,3,4800),(1,6,3200),
(2,2,3600),(2,8,5200),
(3,5,4100),(3,8,5300),
(4,4,2100),(4,6,3100),(4,7,2600),
(5,3,4700),(5,1,5200),
(6,10,4300),
(7,9,3900),
(8,1,5800),
(9,5,3900),(9,8,5000),
(10,4,2200),
(11,7,2800),(11,6,3500),
(12,8,4800),(12,2,3400);
GO

-- Projects
INSERT INTO Project (client_id, title, description, budget_min, budget_max, deadline, status, priority, estimated_hours) VALUES
(1, N'Customer Churn Prediction Model', N'Build an ML model to predict customer churn using historical transaction data.', 4000, 7000, '2027-02-15', N'Open', N'High', 120),
(2, N'Medical Image Classification System', N'Develop a CNN-based system for classifying X-ray images.', 8000, 15000, '2027-03-01', N'Open', N'Urgent', 200),
(3, N'Fraud Detection Pipeline', N'Real-time fraud detection using anomaly detection and supervised models.', 10000, 18000, '2027-01-30', N'Assigned', N'High', 180),
(4, N'Adaptive Learning Recommendation Engine', N'Personalized course recommendation system for online learners.', 5000, 9000, '2027-02-28', N'Open', N'Medium', 140),
(5, N'In-Store Customer Analytics via Computer Vision', N'Track footfall and customer behaviour using cameras.', 12000, 20000, '2027-04-15', N'Open', N'High', 250),
(6, N'Crop Yield Prediction Model', N'Satellite + weather data based yield forecasting.', 6000, 11000, '2027-03-20', N'Under Review', N'Medium', 160),
(7, N'Threat Intelligence NLP System', N'Extract and classify cyber threats from unstructured reports.', 7000, 13000, '2027-02-10', N'Open', N'High', 150),
(8, N'AI Script & Story Generation Tool', N'Generative AI tool for creating video scripts and storyboards.', 4500, 8000, '2027-01-25', N'Completed', N'Medium', 100),
(9, N'Demand Forecasting for Logistics', N'Time-series models for warehouse demand prediction.', 5500, 9500, '2027-03-10', N'In Progress', N'Medium', 130),
(10, N'Smart Energy Consumption Optimizer', N'RL-based system to optimize building energy use.', 9000, 16000, '2027-04-01', N'Open', N'High', 220),
(11, N'Multimodal Urban Traffic Analysis', N'Combine video and sensor data for traffic insights.', 11000, 19000, '2027-05-01', N'Open', N'Medium', 240),
(1, N'LLM-powered Support Chatbot', N'Fine-tuned chatbot for technical customer support.', 3500, 6500, '2027-02-05', N'Open', N'Medium', 90);
GO

-- Project Skills
INSERT INTO ProjectSkill (project_id, skill_id, importance) VALUES
(1,1,N'Critical'),(1,6,N'Required'),
(2,4,N'Critical'),(2,2,N'Required'),
(3,1,N'Critical'),(3,6,N'Required'),
(4,10,N'Critical'),(4,1,N'Required'),
(5,4,N'Critical'),(5,6,N'Required'),
(6,11,N'Critical'),(6,1,N'Required'),
(7,3,N'Critical'),(7,1,N'Required'),
(8,5,N'Critical'),(8,12,N'Required'),
(9,11,N'Critical'),(9,6,N'Required'),
(10,7,N'Critical'),(10,1,N'Required'),
(11,4,N'Critical'),(11,6,N'Required'),
(12,3,N'Critical'),(12,5,N'Required'),(12,12,N'Required');
GO

-- Proposals
INSERT INTO Proposal (project_id, freelancer_id, proposed_amount, cover_letter, estimated_days, status) VALUES
(1, 4, 5800, N'I have built several churn models for SaaS companies using gradient boosting and survival analysis.', 25, N'Submitted'),
(1, 10, 5200, N'Strong background in predictive analytics and time-series features for churn.', 22, N'Submitted'),
(2, 1, 12500, N'Extensive experience with medical imaging CNNs and transfer learning.', 35, N'Submitted'),
(2, 5, 13200, N'Published research in medical computer vision; can deliver a production-ready system.', 40, N'Under Review'),
(3, 4, 14500, N'I have deployed real-time fraud systems for fintech clients.', 30, N'Accepted'),
(4, 7, 7200, N'Specialized in recommendation engines for education platforms.', 28, N'Submitted'),
(5, 1, 16500, N'Computer vision pipeline for retail analytics is one of my core strengths.', 45, N'Submitted'),
(5, 5, 15800, N'Ready to implement multi-camera tracking and heatmaps.', 42, N'Submitted'),
(8, 9, 6200, N'Delivered similar generative content tools for media clients.', 20, N'Accepted'),
(9, 10, 7800, N'Time-series forecasting with external regressors is my specialty.', 28, N'Accepted'),
(12, 2, 5100, N'Have fine-tuned several support chatbots using Llama and Mistral.', 18, N'Submitted'),
(12, 12, 4800, N'Prompt engineering + RAG pipeline for technical support.', 16, N'Submitted'),
(7, 2, 9500, N'NLP threat extraction with custom NER models.', 30, N'Submitted'),
(6, 10, 8500, N'Satellite + tabular fusion models for agriculture.', 32, N'Under Review'),
(10, 8, 13500, N'RL for energy optimization – I have prior industrial experience.', 40, N'Submitted');
GO

-- Assignments
INSERT INTO Assignment (project_id, freelancer_id, proposal_id, agreed_amount, start_date, expected_end_date, status) VALUES
(3, 4, 5, 14500, '2026-11-15', '2026-12-20', N'Active'),
(8, 9, 9, 6200, '2026-10-01', '2026-10-25', N'Completed'),
(9, 10, 10, 7800, '2026-11-01', '2026-12-05', N'Active');
GO

-- Payments
INSERT INTO Payment (assignment_id, amount, payment_date, payment_method, status, transaction_ref) VALUES
(1, 5000.00, '2026-11-20', N'Bank Transfer', N'Completed', N'TXN-FN-001'),
(1, 5000.00, '2026-12-01', N'Bank Transfer', N'Completed', N'TXN-FN-002'),
(2, 3100.00, '2026-10-10', N'PayPal', N'Completed', N'PP-88291'),
(2, 3100.00, '2026-10-28', N'PayPal', N'Completed', N'PP-88345'),
(3, 3900.00, '2026-11-15', N'Stripe', N'Completed', N'ST-99102'),
(3, 2000.00, '2026-12-01', N'Stripe', N'Pending', N'ST-99220');
GO

-- Reviews
INSERT INTO Review (assignment_id, reviewer_type, rating, comment) VALUES
(2, N'Client', 5, N'Excellent work. The generative tool exceeded expectations and was delivered on time.'),
(2, N'Freelancer', 5, N'Great communication and clear requirements from the client.'),
(1, N'Client', 4, N'Solid fraud detection system. Minor delays in documentation but overall good.'),
(3, N'Client', 5, N'Accurate forecasts that are already improving our inventory decisions.');
GO

-- Admin
INSERT INTO Admin (full_name, email, password_hash, role) VALUES
(N'System Administrator', N'admin@aifreelance.com', N'$2b$12$adminhash', N'Admin'),
(N'Platform Manager', N'manager@aifreelance.com', N'$2b$12$mgrhash', N'Manager');
GO

-- ============================================================
-- 4. USER-DEFINED FUNCTIONS
-- ============================================================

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

-- ============================================================
-- 5. VIEWS
-- ============================================================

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

-- ============================================================
-- 6. TRIGGERS
-- ============================================================

-- Trigger 1: After Assignment insert → update Project status + accept/reject proposals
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

-- Trigger 2: After Payment insert (Completed) → auto-complete Assignment/Project when fully paid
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

-- ============================================================
-- 7. STORED PROCEDURES
-- ============================================================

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

-- ============================================================
-- END OF SCHEMA
-- ============================================================
-- Useful test queries after loading:
--
-- SELECT * FROM dbo.vw_freelancer_summary;
-- SELECT * FROM dbo.vw_client_project_summary;
-- SELECT * FROM dbo.vw_project_payment_summary;
-- SELECT * FROM dbo.vw_skill_demand ORDER BY projects_requiring DESC;
-- SELECT dbo.fn_freelancer_avg_rating(4);
-- SELECT dbo.fn_remaining_payment(1);
-- EXEC sp_find_freelancers_by_skill @skill_name = N'Computer Vision', @min_proficiency = N'Advanced';
-- EXEC sp_payment_revenue_report @start_date = '2026-10-01', @end_date = '2026-12-31';
-- EXEC sp_create_project @client_id=1, @title=N'Test Project', @description=N'Demo', @budget_min=1000, @budget_max=3000;
-- ============================================================
