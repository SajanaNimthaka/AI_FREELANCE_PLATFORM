-- 3. SAMPLE DATA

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
(N'UrbanMobility Corp', N'Isabella Walker', N'iwalker@urbanmobility.com', N'$2b$12$examplehash11', N'+1-555-0111', N'Transport', N'Enterprise');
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
(10, 8, 13500, N'RL for energy optimization - I have prior industrial experience.', 40, N'Submitted');
GO

-- Assignments
INSERT INTO Assignment (project_id, freelancer_id, proposal_id, agreed_amount, start_date, expected_end_date, status) VALUES
(3, 4, 5, 14500, '2026-11-15', '2026-12-20', N'Active'),
(8, 9, 9, 6200, '2026-10-01', '2026-10-25', N'Completed'),
(9, 10, 10, 7800, '2026-11-01', '2026-12-05', N'Active');
GO

-- The assignment trigger sets every assigned project to 'Assigned'.
-- Project 9 is meant to be 'In Progress', so restore it here.
UPDATE Project SET status = N'In Progress', updated_at = SYSDATETIME() WHERE project_id = 9;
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