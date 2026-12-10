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
(N'Custom ML Model Development', N'End-to-end development of machine learning models', 30, 1500000.00),
(N'NLP Chatbot Development', N'Conversational AI chatbot using LLMs', 21, 1050000.00),
(N'Computer Vision System', N'Object detection / image analysis system', 25, 1350000.00),
(N'Data Analysis & Insights', N'Exploratory data analysis and business insights', 14, 600000.00),
(N'Generative AI Content System', N'Custom content generation pipelines', 20, 1200000.00),
(N'ML Model Deployment & MLOps', N'Production deployment and monitoring', 15, 900000.00),
(N'AI Strategy Consulting', N'Roadmap and architecture for AI adoption', 10, 750000.00),
(N'Fine-tuning LLMs', N'Domain-specific fine-tuning of large language models', 18, 1650000.00),
(N'Recommendation Engine', N'Personalized recommendation system', 22, 1140000.00),
(N'Speech & Voice AI', N'Custom speech recognition or synthesis solutions', 28, 1260000.00);
GO

-- Clients
INSERT INTO Client (organization_name, contact_name, email, password_hash, phone, industry, company_size) VALUES
(N'TechNova Solutions', N'Sarah Johnson', N'sarah@technova.com', N'pbkdf2_sha256$100000$d57396879560139d$01f7104d3f346c4ba1850a098da17c1a5385667642be25a77e702fbdf0a657cb', N'+1-555-0101', N'Software', N'SME'),
(N'HealthAI Labs', N'Dr. Michael Chen', N'mchen@healthai.org', N'pbkdf2_sha256$100000$0944b474d81d5bc1$ace489f423c07792a271f20a4987ad247a76e73cd2bbfe4371945c1f5574cae0', N'+1-555-0102', N'Healthcare', N'Startup'),
(N'FinServe Global', N'Emma Williams', N'ewilliams@finserve.com', N'pbkdf2_sha256$100000$cde5a954edef0af6$ae9835d3abaf5af74e73dc6ccdf6b62d7fe240966eb591362030ad54140d5a6d', N'+1-555-0103', N'Finance', N'Enterprise'),
(N'EduSmart Platforms', N'James Brown', N'jbrown@edusmart.edu', N'pbkdf2_sha256$100000$6e4019dd02fa7b99$52453f2a9c38f35044b394bc89e3075f01c9a954c156f28dafe78cf02a95e119', N'+1-555-0104', N'Education', N'SME'),
(N'RetailVision Inc', N'Olivia Martinez', N'omartinez@retailvision.com', N'pbkdf2_sha256$100000$6f628d8dabb4f4ad$ac0aca88a4a29b875b7f93c6f0d2911dd5c3882b8434132e4d91380383709747', N'+1-555-0105', N'Retail', N'Enterprise'),
(N'AgriTech Dynamics', N'Liam Anderson', N'landerson@agritech.io', N'pbkdf2_sha256$100000$55d12f3285fdd325$8c13f644802af5601cafa8f4e344af5c8c03a05dcc6713f2c5614e1d073c643b', N'+1-555-0106', N'Agriculture', N'Startup'),
(N'SecureNet Systems', N'Sophia Taylor', N'staylor@securenet.com', N'pbkdf2_sha256$100000$d8b9e371c0efeb08$162528d3534586b53afabd2e4de29611c4d18e3a1a303015a42abdde40112631', N'+1-555-0107', N'Cybersecurity', N'SME'),
(N'MediaGen Studios', N'Noah Harris', N'nharris@mediagen.tv', N'pbkdf2_sha256$100000$afc7f30c07420118$f36ee3543e8850961d52ecb4e9b22a42f81c9d9b3854ca99f521826777993ee4', N'+1-555-0108', N'Media', N'SME'),
(N'LogiFlow Analytics', N'Ava Clark', N'aclark@logiflow.com', N'pbkdf2_sha256$100000$8ecd2a8e1357e74e$01978892306da40918790111c1ab5c0576d225d1ccfa36ac8de33f3da56092b2', N'+1-555-0109', N'Logistics', N'Enterprise'),
(N'GreenEnergy AI', N'William Lewis', N'wlewis@greenenergy.ai', N'pbkdf2_sha256$100000$7d17c6ecbc81db1f$141c496bd81e4ee8fa7acb9fdd1083b8d5f65c2061e7071aeda0eeab7a0657d4', N'+1-555-0110', N'Energy', N'Startup'),
(N'UrbanMobility Corp', N'Isabella Walker', N'iwalker@urbanmobility.com', N'pbkdf2_sha256$100000$e6eafc49e472215a$cb256a0a55de3c9d283caa1fd2f0e58305b3b3c49d5603352e8646bfce0e060a', N'+1-555-0111', N'Transport', N'Enterprise');
GO

-- Freelancers
INSERT INTO Freelancer (full_name, email, password_hash, phone, bio, experience_years, hourly_rate, location, availability) VALUES
(N'Alex Rivera', N'alex.rivera@email.com', N'pbkdf2_sha256$100000$ed9619dc1b0960a0$f4a37ac13d631579c986cc2169e8676dcc5077218fbb8180cd8cce67cb0412d4', N'+1-555-1001', N'ML engineer specializing in deep learning and computer vision.', 6.5, 85.00, N'San Francisco, USA', N'Available'),
(N'Priya Sharma', N'priya.sharma@email.com', N'pbkdf2_sha256$100000$fea405e532956ea2$2bcbc7ed08b6d20da66bda0afbd57703790bf3fba05a4ae85cbeb982bdb490f0', N'+1-555-1002', N'NLP expert with experience in LLMs and chatbots.', 5.0, 75.00, N'Bangalore, India', N'Available'),
(N'Marcus Lee', N'marcus.lee@email.com', N'pbkdf2_sha256$100000$c20f045d60295957$59ad37fd1ea314a4ac230318f01a8e44bd85193d111d819ac14609efd481da5d', N'+1-555-1003', N'Full-stack AI developer focused on generative models.', 4.5, 70.00, N'Toronto, Canada', N'Busy'),
(N'Elena Petrova', N'elena.petrova@email.com', N'pbkdf2_sha256$100000$ebc93ceeda617cde$015a01002e1f11115028363dd262f73db668acaa61fa7a28f37ece3a4b84e41b', N'+1-555-1004', N'Data scientist and MLOps specialist.', 7.0, 90.00, N'Berlin, Germany', N'Available'),
(N'Jamal Washington', N'jamal.w@email.com', N'pbkdf2_sha256$100000$9bfa67f7e87cf0d7$1f97fa194605ee251eb769e480e819a8b7e6197775d86af95ded40a08142b589', N'+1-555-1005', N'Computer vision researcher turned consultant.', 8.0, 95.00, N'New York, USA', N'Available'),
(N'Yuki Tanaka', N'yuki.tanaka@email.com', N'pbkdf2_sha256$100000$03a70f04a4fec015$1552069c0a3e1d0b6c6e38966cd4e3a8bf1fd672d6c58698859e6f9e6cf6bc2b', N'+1-555-1006', N'Speech recognition and multimodal AI.', 5.5, 80.00, N'Tokyo, Japan', N'Not Available'),
(N'Sofia Rossi', N'sofia.rossi@email.com', N'pbkdf2_sha256$100000$79eee6034463777a$f27cc86640df8ee7a6b0aee6886d0e92f3867c13c31a0d755c86e65fce446fa8', N'+1-555-1007', N'Recommendation systems and personalization.', 4.0, 65.00, N'Milan, Italy', N'Available'),
(N'David Kim', N'david.kim@email.com', N'pbkdf2_sha256$100000$c68d79a7db322b3c$b9e18d7f85d4e6cb21c0a30090cfc230d64518be66b6446586992aa6f54a3ddb', N'+1-555-1008', N'Reinforcement learning and autonomous systems.', 6.0, 88.00, N'Seoul, South Korea', N'Busy'),
(N'Aisha Patel', N'aisha.patel@email.com', N'pbkdf2_sha256$100000$6d5296b43454e052$b7b4d9767201336fd3d6b49d5fe591f2f42d6f6efd72b929db89776dd8d8204e', N'+1-555-1009', N'Generative AI and creative applications.', 3.5, 60.00, N'London, UK', N'Available'),
(N'Carlos Mendes', N'carlos.m@email.com', N'pbkdf2_sha256$100000$90c512331100a097$1078d504cc40a24addb315bc4f6211f94dd592cc85310a5aa526d87b5ba8e3c2', N'+1-555-1010', N'Time-series forecasting and predictive analytics.', 5.0, 72.00, N'São Paulo, Brazil', N'Available'),
(N'Hannah Müller', N'hannah.m@email.com', N'pbkdf2_sha256$100000$8a8e27b8a6c5cd59$7f31ee21197b7fce0dcf63945d9f3996413e3cda72437b4d75ef6a7e56a48943', N'+1-555-1011', N'AI strategy and enterprise deployment.', 9.0, 110.00, N'Munich, Germany', N'Available'),
(N'Omar Hassan', N'omar.hassan@email.com', N'pbkdf2_sha256$100000$63edb71cc2752595$df50dc36d95f6e5a7184c3c2c17d5362bb18968b2eec2919f79147863a758897', N'+1-555-1012', N'Prompt engineering and LLM fine-tuning.', 3.0, 55.00, N'Dubai, UAE', N'Available');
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
(1,1,1650000),(1,3,1440000),(1,6,960000),
(2,2,1080000),(2,8,1560000),
(3,5,1230000),(3,8,1590000),
(4,4,630000),(4,6,930000),(4,7,780000),
(5,3,1410000),(5,1,1560000),
(6,10,1290000),
(7,9,1170000),
(8,1,1740000),
(9,5,1170000),(9,8,1500000),
(10,4,660000),
(11,7,840000),(11,6,1050000),
(12,8,1440000),(12,2,1020000);
GO

-- Projects
INSERT INTO Project (client_id, title, description, budget_min, budget_max, deadline, status, priority, estimated_hours) VALUES
(1, N'Customer Churn Prediction Model', N'Build an ML model to predict customer churn using historical transaction data.', 1200000, 2100000, '2027-02-15', N'Open', N'High', 120),
(2, N'Medical Image Classification System', N'Develop a CNN-based system for classifying X-ray images.', 2400000, 4500000, '2027-03-01', N'Open', N'Urgent', 200),
(3, N'Fraud Detection Pipeline', N'Real-time fraud detection using anomaly detection and supervised models.', 3000000, 5400000, '2027-01-30', N'Assigned', N'High', 180),
(4, N'Adaptive Learning Recommendation Engine', N'Personalized course recommendation system for online learners.', 1500000, 2700000, '2027-02-28', N'Open', N'Medium', 140),
(5, N'In-Store Customer Analytics via Computer Vision', N'Track footfall and customer behaviour using cameras.', 3600000, 6000000, '2027-04-15', N'Open', N'High', 250),
(6, N'Crop Yield Prediction Model', N'Satellite + weather data based yield forecasting.', 1800000, 3300000, '2027-03-20', N'Under Review', N'Medium', 160),
(7, N'Threat Intelligence NLP System', N'Extract and classify cyber threats from unstructured reports.', 2100000, 3900000, '2027-02-10', N'Open', N'High', 150),
(8, N'AI Script & Story Generation Tool', N'Generative AI tool for creating video scripts and storyboards.', 1350000, 2400000, '2027-01-25', N'Completed', N'Medium', 100),
(9, N'Demand Forecasting for Logistics', N'Time-series models for warehouse demand prediction.', 1650000, 2850000, '2027-03-10', N'In Progress', N'Medium', 130),
(10, N'Smart Energy Consumption Optimizer', N'RL-based system to optimize building energy use.', 2700000, 4800000, '2027-04-01', N'Open', N'High', 220),
(11, N'Multimodal Urban Traffic Analysis', N'Combine video and sensor data for traffic insights.', 3300000, 5700000, '2027-05-01', N'Open', N'Medium', 240),
(1, N'LLM-powered Support Chatbot', N'Fine-tuned chatbot for technical customer support.', 1050000, 1950000, '2027-02-05', N'Open', N'Medium', 90);
GO

-- Additional projects (13-20): delivered, in-progress and cancelled work
INSERT INTO Project (client_id, title, description, budget_min, budget_max, deadline, status, priority, estimated_hours) VALUES
(2, N'Clinical Notes Summarisation', N'NLP tool that summarises doctors'' notes into structured records.', 2100000, 3000000, '2026-07-15', N'Completed', N'High', 140),
(4, N'Speech-to-Text for Lecture Capture', N'Automatic transcription of recorded lectures with speaker labels.', 1650000, 2400000, '2026-07-30', N'Completed', N'Medium', 110),
(5, N'Shelf Stock Detection', N'Computer vision system that detects empty shelves from store cameras.', 2700000, 3600000, '2026-08-25', N'Completed', N'High', 180),
(6, N'Pest Outbreak Image Classifier', N'Deep learning model that identifies crop pests from photos.', 2400000, 3150000, '2026-09-05', N'Completed', N'Medium', 150),
(7, N'Phishing Email Detector', N'NLP classifier that flags phishing emails for security teams.', 1350000, 1950000, '2026-09-10', N'Completed', N'High', 90),
(10, N'Solar Output Forecasting', N'Time-series forecasting of solar farm output for grid planning.', 1950000, 2550000, '2026-12-20', N'In Progress', N'Medium', 130),
(8, N'Marketing Copy Generator', N'Generative AI tool producing on-brand marketing copy.', 1200000, 1800000, '2026-12-15', N'In Progress', N'Low', 80),
(9, N'Route Optimisation RL Agent', N'Reinforcement learning agent for delivery route planning.', 3000000, 4200000, '2027-01-15', N'Cancelled', N'Medium', 200);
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

-- Skills for the additional projects
INSERT INTO ProjectSkill (project_id, skill_id, importance) VALUES
(13,3,N'Critical'),(13,5,N'Required'),
(14,9,N'Critical'),(14,3,N'Required'),
(15,4,N'Critical'),(15,2,N'Required'),
(16,4,N'Critical'),(16,2,N'Required'),
(17,3,N'Critical'),(17,12,N'Required'),
(18,11,N'Critical'),(18,6,N'Required'),
(19,5,N'Critical'),(19,12,N'Required'),
(20,7,N'Critical'),(20,6,N'Required');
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

-- Additional proposals (ids 16-30): winners are Accepted, competing bids Rejected
INSERT INTO Proposal (project_id, freelancer_id, proposed_amount, cover_letter, estimated_days, status) VALUES
(13, 2, 8800, N'Built clinical NLP summarisation pipelines using fine-tuned transformer models.', 40, N'Accepted'),
(13, 12, 9400, N'LLM prompting and RAG approach for summarising medical notes.', 35, N'Rejected'),
(14, 6, 6900, N'Speech recognition specialist with diarisation experience.', 40, N'Accepted'),
(14, 2, 7400, N'Transformer-based ASR post-processing and punctuation restoration.', 38, N'Rejected'),
(15, 5, 10500, N'Retail shelf analytics with real-time object detection.', 50, N'Accepted'),
(15, 1, 11000, N'YOLO-based pipeline with edge deployment.', 45, N'Rejected'),
(16, 1, 9200, N'CNN classifiers for agriculture imagery with transfer learning.', 50, N'Accepted'),
(16, 5, 9800, N'Computer vision for field imagery with explainability maps.', 48, N'Rejected'),
(17, 12, 5400, N'Fine-tuned text classifiers for phishing and spam detection.', 35, N'Accepted'),
(17, 2, 5900, N'NLP threat classification with custom entity recognition.', 30, N'Rejected'),
(18, 10, 7200, N'Forecasting with weather regressors and LSTM models.', 105, N'Accepted'),
(18, 4, 7900, N'Forecasting pipeline with MLOps monitoring.', 100, N'Rejected'),
(19, 3, 4800, N'Generative AI copy tools with brand-voice tuning.', 90, N'Accepted'),
(19, 9, 5200, N'Prompt-engineered content generator with review workflow.', 85, N'Rejected'),
(20, 8, 12000, N'Reinforcement learning for vehicle routing.', 60, N'Withdrawn');
GO

-- Assignments
INSERT INTO Assignment (project_id, freelancer_id, proposal_id, agreed_amount, start_date, expected_end_date, status) VALUES
(3, 4, 5, 4350000, '2026-11-15', '2026-12-20', N'Active'),
(8, 9, 9, 1860000, '2026-10-01', '2026-10-25', N'Completed'),
(9, 10, 10, 2340000, '2026-11-01', '2026-12-05', N'Active');
GO

-- Additional assignments (ids 4-10)
INSERT INTO Assignment (project_id, freelancer_id, proposal_id, agreed_amount, start_date, expected_end_date, actual_end_date, status) VALUES
(13, 2, 16, 2640000, '2026-06-01', '2026-07-10', '2026-07-12', N'Completed'),
(14, 6, 18, 2070000, '2026-06-15', '2026-07-25', '2026-07-27', N'Completed'),
(15, 5, 20, 3150000, '2026-07-01', '2026-08-20', '2026-08-22', N'Completed'),
(16, 1, 22, 2760000, '2026-07-10', '2026-08-30', '2026-09-01', N'Completed'),
(17, 12, 24, 1620000, '2026-08-01', '2026-09-05', '2026-09-07', N'Completed'),
(18, 10, 26, 2160000, '2026-09-01', '2026-12-20', NULL, N'Active'),
(19, 3, 28, 1440000, '2026-09-15', '2026-12-15', NULL, N'Active');
GO

-- Payments
INSERT INTO Payment (assignment_id, amount, payment_date, payment_method, status, transaction_ref) VALUES
(1, 1500000.00, '2026-11-20', N'Bank Transfer', N'Completed', N'TXN-FN-001'),
(1, 1500000.00, '2026-12-01', N'Bank Transfer', N'Completed', N'TXN-FN-002'),
(2, 930000.00, '2026-10-10', N'PayPal', N'Completed', N'PP-88291'),
(2, 930000.00, '2026-10-28', N'PayPal', N'Completed', N'PP-88345'),
(3, 1170000.00, '2026-11-15', N'Stripe', N'Completed', N'ST-99102'),
(3, 600000.00, '2026-12-01', N'Stripe', N'Pending', N'ST-99220');
GO

-- Additional payments (all before October 2026 so earlier report ranges are unchanged)
INSERT INTO Payment (assignment_id, amount, payment_date, payment_method, status, transaction_ref) VALUES
(4, 1320000.00, '2026-06-05', N'Bank Transfer', N'Completed', N'TXN-FN-101'),
(4, 1320000.00, '2026-07-12', N'Bank Transfer', N'Completed', N'TXN-FN-102'),
(5, 1035000.00, '2026-06-20', N'PayPal', N'Completed', N'PP-90110'),
(5, 1035000.00, '2026-07-27', N'PayPal', N'Completed', N'PP-90245'),
(6, 1575000.00, '2026-07-05', N'Stripe', N'Completed', N'ST-90311'),
(6, 1575000.00, '2026-08-22', N'Stripe', N'Completed', N'ST-90412'),
(7, 1380000.00, '2026-07-15', N'Credit Card', N'Completed', N'CC-70021'),
(7, 1380000.00, '2026-09-01', N'Credit Card', N'Completed', N'CC-70134'),
(8, 810000.00, '2026-08-05', N'Bank Transfer', N'Completed', N'TXN-FN-103'),
(8, 810000.00, '2026-09-07', N'Bank Transfer', N'Completed', N'TXN-FN-104'),
(9, 1080000.00, '2026-09-05', N'Stripe', N'Completed', N'ST-90560'),
(10, 720000.00, '2026-09-20', N'PayPal', N'Completed', N'PP-90688'),
(10, 720000.00, '2026-09-25', N'PayPal', N'Failed', N'PP-90701');
GO

-- Reviews
INSERT INTO Review (assignment_id, reviewer_type, rating, comment) VALUES
(2, N'Client', 5, N'Excellent work. The generative tool exceeded expectations and was delivered on time.'),
(2, N'Freelancer', 5, N'Great communication and clear requirements from the client.'),
(1, N'Client', 4, N'Solid fraud detection system. Minor delays in documentation but overall good.'),
(3, N'Client', 5, N'Accurate forecasts that are already improving our inventory decisions.');
GO

-- Additional reviews
INSERT INTO Review (assignment_id, reviewer_type, rating, comment) VALUES
(4, N'Client', 5, N'The summaries are accurate and saved our clinicians hours every week.'),
(4, N'Freelancer', 5, N'Very responsive client with clear medical terminology guidance.'),
(5, N'Client', 4, N'Good transcription accuracy; speaker labels needed one extra revision.'),
(5, N'Freelancer', 5, N'Smooth project and quick approvals.'),
(6, N'Client', 5, N'Detection works well across all our store layouts.'),
(6, N'Freelancer', 4, N'Great collaboration, camera data arrived a little late.'),
(7, N'Client', 4, N'Reliable classifier, documentation could be more detailed.'),
(8, N'Client', 5, N'Caught phishing emails our previous filter missed.'),
(8, N'Freelancer', 4, N'Clear requirements and fair feedback.');
GO

-- Admin
INSERT INTO Admin (full_name, email, password_hash, role) VALUES
(N'System Administrator', N'admin@aifreelance.com', N'pbkdf2_sha256$100000$eb187d4f01ce4a52$87467ba8d098788645e3ce141e3beafac1ef5656a3c3eba20a72f965ec4e5b23', N'Admin'),
(N'Platform Manager', N'manager@aifreelance.com', N'pbkdf2_sha256$100000$bdbca0358fdff01f$041e69b2b356eec67e8fca3fbc5ff1278e4c2e437ee672a6231bc6630e155e74', N'Manager');
GO

-- Additional staff accounts
INSERT INTO Admin (full_name, email, password_hash, role, status) VALUES
(N'Nimali Perera', N'nimali@aifreelance.com', N'pbkdf2_sha256$100000$5f712bd2f1a65f68$e681f97d8f4e803327e69ccc3cf6b03c6cd975964394639492e1ff0eb9542e31', N'Admin', N'Active'),
(N'Kasun Fernando', N'kasun@aifreelance.com', N'pbkdf2_sha256$100000$ccda6edd2a28e90b$77c4a1c169a4495264e47378f1afc781e9f54bdad884e30ca96f661150ac8f88', N'Manager', N'Active'),
(N'Tharindu Silva', N'tharindu@aifreelance.com', N'pbkdf2_sha256$100000$1484947936d0ef41$55d7685387fda9c8ba3583b0cbc5a99567146a216c2ff06700e0ab557afc4e4b', N'Support', N'Active'),
(N'Ishara Jayawardena', N'ishara@aifreelance.com', N'pbkdf2_sha256$100000$d8127432c3edbdbb$75957aafc6acebd1b2016a90a34232429fac81eaa1d064ffec64e96ace46f2df', N'Support', N'Active'),
(N'Dilani Wickramasinghe', N'dilani@aifreelance.com', N'pbkdf2_sha256$100000$a5aaf00ca0565d44$eb200f1e7a003fd17ded03910d43a2d6c75ca6e4a273a766cd0132a045b93acb', N'Manager', N'Active'),
(N'Ruwan Gunasekara', N'ruwan@aifreelance.com', N'pbkdf2_sha256$100000$dec6da2e2dfbb12e$0681e40e67191289715ffb2e05e3374b226f2553bcd48c8bbf374b719176b79d', N'Support', N'Inactive'),
(N'Sachini Abeysekara', N'sachini@aifreelance.com', N'pbkdf2_sha256$100000$eb6f832beed16d1e$e844931d67a6249ea47bc24a63052f7225b551417feeb3eab0dc00d4eb13eb89', N'Admin', N'Active'),
(N'Chamara Bandara', N'chamara@aifreelance.com', N'pbkdf2_sha256$100000$c13de9cee463f749$f51a0ac2d95688cb3f4ebfb1598bc41f773329172ef7b3a079d0c04b758ccdef', N'Support', N'Active');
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
-- EXEC sp_create_project @client_id=1, @title=N'Test Project', @description=N'Demo', @budget_min=300000, @budget_max=900000;
-- ============================================================
