-- Sample data (converted from FULL_schema_sqlserver.sql)
INSERT INTO AISkill (skill_name, category, description) VALUES
('Machine Learning', 'Machine Learning', 'Supervised and unsupervised learning algorithms'),
('Deep Learning', 'Machine Learning', 'Neural networks, CNNs, RNNs, Transformers'),
('Natural Language Processing', 'NLP', 'Text processing, sentiment analysis, LLMs'),
('Computer Vision', 'Computer Vision', 'Image classification, object detection, segmentation'),
('Generative AI', 'Generative AI', 'GANs, Diffusion models, LLMs for content generation'),
('Data Analytics', 'Data Science', 'Statistical analysis, visualization, BI'),
('Reinforcement Learning', 'Machine Learning', 'Q-learning, policy gradients, RLHF'),
('MLOps', 'Engineering', 'Model deployment, monitoring, CI/CD for ML'),
('Speech Recognition', 'NLP', 'ASR, TTS, voice interfaces'),
('Recommendation Systems', 'Machine Learning', 'Collaborative filtering, content-based recommenders'),
('Time Series Forecasting', 'Data Science', 'ARIMA, LSTM forecasting, demand prediction'),
('Prompt Engineering', 'Generative AI', 'Designing effective prompts for LLMs');

INSERT INTO AIService (service_name, description, typical_duration_days, base_price) VALUES
('Custom ML Model Development', 'End-to-end development of machine learning models', 30, 1500000.00),
('NLP Chatbot Development', 'Conversational AI chatbot using LLMs', 21, 1050000.00),
('Computer Vision System', 'Object detection / image analysis system', 25, 1350000.00),
('Data Analysis & Insights', 'Exploratory data analysis and business insights', 14, 600000.00),
('Generative AI Content System', 'Custom content generation pipelines', 20, 1200000.00),
('ML Model Deployment & MLOps', 'Production deployment and monitoring', 15, 900000.00),
('AI Strategy Consulting', 'Roadmap and architecture for AI adoption', 10, 750000.00),
('Fine-tuning LLMs', 'Domain-specific fine-tuning of large language models', 18, 1650000.00),
('Recommendation Engine', 'Personalized recommendation system', 22, 1140000.00),
('Speech & Voice AI', 'Custom speech recognition or synthesis solutions', 28, 1260000.00);

INSERT INTO Client (organization_name, contact_name, email, password_hash, phone, industry, company_size) VALUES
('TechNova Solutions', 'Sarah Johnson', 'sarah@technova.com', 'pbkdf2_sha256$100000$d57396879560139d$01f7104d3f346c4ba1850a098da17c1a5385667642be25a77e702fbdf0a657cb', '+1-555-0101', 'Software', 'SME'),
('HealthAI Labs', 'Dr. Michael Chen', 'mchen@healthai.org', 'pbkdf2_sha256$100000$0944b474d81d5bc1$ace489f423c07792a271f20a4987ad247a76e73cd2bbfe4371945c1f5574cae0', '+1-555-0102', 'Healthcare', 'Startup'),
('FinServe Global', 'Emma Williams', 'ewilliams@finserve.com', 'pbkdf2_sha256$100000$cde5a954edef0af6$ae9835d3abaf5af74e73dc6ccdf6b62d7fe240966eb591362030ad54140d5a6d', '+1-555-0103', 'Finance', 'Enterprise'),
('EduSmart Platforms', 'James Brown', 'jbrown@edusmart.edu', 'pbkdf2_sha256$100000$6e4019dd02fa7b99$52453f2a9c38f35044b394bc89e3075f01c9a954c156f28dafe78cf02a95e119', '+1-555-0104', 'Education', 'SME'),
('RetailVision Inc', 'Olivia Martinez', 'omartinez@retailvision.com', 'pbkdf2_sha256$100000$6f628d8dabb4f4ad$ac0aca88a4a29b875b7f93c6f0d2911dd5c3882b8434132e4d91380383709747', '+1-555-0105', 'Retail', 'Enterprise'),
('AgriTech Dynamics', 'Liam Anderson', 'landerson@agritech.io', 'pbkdf2_sha256$100000$55d12f3285fdd325$8c13f644802af5601cafa8f4e344af5c8c03a05dcc6713f2c5614e1d073c643b', '+1-555-0106', 'Agriculture', 'Startup'),
('SecureNet Systems', 'Sophia Taylor', 'staylor@securenet.com', 'pbkdf2_sha256$100000$d8b9e371c0efeb08$162528d3534586b53afabd2e4de29611c4d18e3a1a303015a42abdde40112631', '+1-555-0107', 'Cybersecurity', 'SME'),
('MediaGen Studios', 'Noah Harris', 'nharris@mediagen.tv', 'pbkdf2_sha256$100000$afc7f30c07420118$f36ee3543e8850961d52ecb4e9b22a42f81c9d9b3854ca99f521826777993ee4', '+1-555-0108', 'Media', 'SME'),
('LogiFlow Analytics', 'Ava Clark', 'aclark@logiflow.com', 'pbkdf2_sha256$100000$8ecd2a8e1357e74e$01978892306da40918790111c1ab5c0576d225d1ccfa36ac8de33f3da56092b2', '+1-555-0109', 'Logistics', 'Enterprise'),
('GreenEnergy AI', 'William Lewis', 'wlewis@greenenergy.ai', 'pbkdf2_sha256$100000$7d17c6ecbc81db1f$141c496bd81e4ee8fa7acb9fdd1083b8d5f65c2061e7071aeda0eeab7a0657d4', '+1-555-0110', 'Energy', 'Startup'),
('UrbanMobility Corp', 'Isabella Walker', 'iwalker@urbanmobility.com', 'pbkdf2_sha256$100000$e6eafc49e472215a$cb256a0a55de3c9d283caa1fd2f0e58305b3b3c49d5603352e8646bfce0e060a', '+1-555-0111', 'Transport', 'Enterprise');

INSERT INTO Freelancer (full_name, email, password_hash, phone, bio, experience_years, hourly_rate, location, availability) VALUES
('Alex Rivera', 'alex.rivera@email.com', 'pbkdf2_sha256$100000$ed9619dc1b0960a0$f4a37ac13d631579c986cc2169e8676dcc5077218fbb8180cd8cce67cb0412d4', '+1-555-1001', 'ML engineer specializing in deep learning and computer vision.', 6.5, 25500.00, 'San Francisco, USA', 'Available'),
('Priya Sharma', 'priya.sharma@email.com', 'pbkdf2_sha256$100000$fea405e532956ea2$2bcbc7ed08b6d20da66bda0afbd57703790bf3fba05a4ae85cbeb982bdb490f0', '+1-555-1002', 'NLP expert with experience in LLMs and chatbots.', 5.0, 22500.00, 'Bangalore, India', 'Available'),
('Marcus Lee', 'marcus.lee@email.com', 'pbkdf2_sha256$100000$c20f045d60295957$59ad37fd1ea314a4ac230318f01a8e44bd85193d111d819ac14609efd481da5d', '+1-555-1003', 'Full-stack AI developer focused on generative models.', 4.5, 21000.00, 'Toronto, Canada', 'Busy'),
('Elena Petrova', 'elena.petrova@email.com', 'pbkdf2_sha256$100000$ebc93ceeda617cde$015a01002e1f11115028363dd262f73db668acaa61fa7a28f37ece3a4b84e41b', '+1-555-1004', 'Data scientist and MLOps specialist.', 7.0, 27000.00, 'Berlin, Germany', 'Available'),
('Jamal Washington', 'jamal.w@email.com', 'pbkdf2_sha256$100000$9bfa67f7e87cf0d7$1f97fa194605ee251eb769e480e819a8b7e6197775d86af95ded40a08142b589', '+1-555-1005', 'Computer vision researcher turned consultant.', 8.0, 28500.00, 'New York, USA', 'Available'),
('Yuki Tanaka', 'yuki.tanaka@email.com', 'pbkdf2_sha256$100000$03a70f04a4fec015$1552069c0a3e1d0b6c6e38966cd4e3a8bf1fd672d6c58698859e6f9e6cf6bc2b', '+1-555-1006', 'Speech recognition and multimodal AI.', 5.5, 24000.00, 'Tokyo, Japan', 'Not Available'),
('Sofia Rossi', 'sofia.rossi@email.com', 'pbkdf2_sha256$100000$79eee6034463777a$f27cc86640df8ee7a6b0aee6886d0e92f3867c13c31a0d755c86e65fce446fa8', '+1-555-1007', 'Recommendation systems and personalization.', 4.0, 19500.00, 'Milan, Italy', 'Available'),
('David Kim', 'david.kim@email.com', 'pbkdf2_sha256$100000$c68d79a7db322b3c$b9e18d7f85d4e6cb21c0a30090cfc230d64518be66b6446586992aa6f54a3ddb', '+1-555-1008', 'Reinforcement learning and autonomous systems.', 6.0, 26400.00, 'Seoul, South Korea', 'Busy'),
('Aisha Patel', 'aisha.patel@email.com', 'pbkdf2_sha256$100000$6d5296b43454e052$b7b4d9767201336fd3d6b49d5fe591f2f42d6f6efd72b929db89776dd8d8204e', '+1-555-1009', 'Generative AI and creative applications.', 3.5, 18000.00, 'London, UK', 'Available'),
('Carlos Mendes', 'carlos.m@email.com', 'pbkdf2_sha256$100000$90c512331100a097$1078d504cc40a24addb315bc4f6211f94dd592cc85310a5aa526d87b5ba8e3c2', '+1-555-1010', 'Time-series forecasting and predictive analytics.', 5.0, 21600.00, 'São Paulo, Brazil', 'Available'),
('Hannah Müller', 'hannah.m@email.com', 'pbkdf2_sha256$100000$8a8e27b8a6c5cd59$7f31ee21197b7fce0dcf63945d9f3996413e3cda72437b4d75ef6a7e56a48943', '+1-555-1011', 'AI strategy and enterprise deployment.', 9.0, 33000.00, 'Munich, Germany', 'Available'),
('Omar Hassan', 'omar.hassan@email.com', 'pbkdf2_sha256$100000$63edb71cc2752595$df50dc36d95f6e5a7184c3c2c17d5362bb18968b2eec2919f79147863a758897', '+1-555-1012', 'Prompt engineering and LLM fine-tuning.', 3.0, 16500.00, 'Dubai, UAE', 'Available');

INSERT INTO FreelancerSkill (freelancer_id, skill_id, proficiency, years_experience) VALUES
(1,1,'Expert',6.0),(1,2,'Advanced',5.0),(1,4,'Expert',6.5),
(2,3,'Expert',5.0),(2,5,'Advanced',3.5),(2,9,'Intermediate',2.0),
(3,5,'Expert',4.0),(3,2,'Advanced',3.5),(3,1,'Intermediate',2.0),
(4,6,'Expert',7.0),(4,8,'Expert',6.0),(4,1,'Advanced',5.0),
(5,4,'Expert',8.0),(5,2,'Advanced',6.0),(5,1,'Advanced',5.5),
(6,9,'Expert',5.0),(6,3,'Advanced',4.0),
(7,10,'Expert',4.0),(7,1,'Advanced',3.5),
(8,7,'Expert',6.0),(8,1,'Advanced',5.0),
(9,5,'Expert',3.5),(9,12,'Expert',3.0),
(10,11,'Expert',5.0),(10,6,'Advanced',4.5),
(11,8,'Expert',8.0),(11,1,'Advanced',7.0),(11,6,'Advanced',6.0),
(12,12,'Expert',3.0),(12,5,'Advanced',2.5),(12,3,'Intermediate',2.0);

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

INSERT INTO Project (client_id, title, description, budget_min, budget_max, deadline, status, priority, estimated_hours) VALUES
(1, 'Customer Churn Prediction Model', 'Build an ML model to predict customer churn using historical transaction data.', 1200000, 2100000, '2027-02-15', 'Open', 'High', 120),
(2, 'Medical Image Classification System', 'Develop a CNN-based system for classifying X-ray images.', 2400000, 4500000, '2027-03-01', 'Open', 'Urgent', 200),
(3, 'Fraud Detection Pipeline', 'Real-time fraud detection using anomaly detection and supervised models.', 3000000, 5400000, '2027-01-30', 'Assigned', 'High', 180),
(4, 'Adaptive Learning Recommendation Engine', 'Personalized course recommendation system for online learners.', 1500000, 2700000, '2027-02-28', 'Open', 'Medium', 140),
(5, 'In-Store Customer Analytics via Computer Vision', 'Track footfall and customer behaviour using cameras.', 3600000, 6000000, '2027-04-15', 'Open', 'High', 250),
(6, 'Crop Yield Prediction Model', 'Satellite + weather data based yield forecasting.', 1800000, 3300000, '2027-03-20', 'Under Review', 'Medium', 160),
(7, 'Threat Intelligence NLP System', 'Extract and classify cyber threats from unstructured reports.', 2100000, 3900000, '2027-02-10', 'Open', 'High', 150),
(8, 'AI Script & Story Generation Tool', 'Generative AI tool for creating video scripts and storyboards.', 1350000, 2400000, '2027-01-25', 'Completed', 'Medium', 100),
(9, 'Demand Forecasting for Logistics', 'Time-series models for warehouse demand prediction.', 1650000, 2850000, '2027-03-10', 'In Progress', 'Medium', 130),
(10, 'Smart Energy Consumption Optimizer', 'RL-based system to optimize building energy use.', 2700000, 4800000, '2027-04-01', 'Open', 'High', 220),
(11, 'Multimodal Urban Traffic Analysis', 'Combine video and sensor data for traffic insights.', 3300000, 5700000, '2027-05-01', 'Open', 'Medium', 240),
(1, 'LLM-powered Support Chatbot', 'Fine-tuned chatbot for technical customer support.', 1050000, 1950000, '2027-02-05', 'Open', 'Medium', 90);

INSERT INTO Project (client_id, title, description, budget_min, budget_max, deadline, status, priority, estimated_hours) VALUES
(2, 'Clinical Notes Summarisation', 'NLP tool that summarises doctors'' notes into structured records.', 2100000, 3000000, '2026-07-15', 'Completed', 'High', 140),
(4, 'Speech-to-Text for Lecture Capture', 'Automatic transcription of recorded lectures with speaker labels.', 1650000, 2400000, '2026-07-30', 'Completed', 'Medium', 110),
(5, 'Shelf Stock Detection', 'Computer vision system that detects empty shelves from store cameras.', 2700000, 3600000, '2026-08-25', 'Completed', 'High', 180),
(6, 'Pest Outbreak Image Classifier', 'Deep learning model that identifies crop pests from photos.', 2400000, 3150000, '2026-09-05', 'Completed', 'Medium', 150),
(7, 'Phishing Email Detector', 'NLP classifier that flags phishing emails for security teams.', 1350000, 1950000, '2026-09-10', 'Completed', 'High', 90),
(10, 'Solar Output Forecasting', 'Time-series forecasting of solar farm output for grid planning.', 1950000, 2550000, '2026-12-20', 'In Progress', 'Medium', 130),
(8, 'Marketing Copy Generator', 'Generative AI tool producing on-brand marketing copy.', 1200000, 1800000, '2026-12-15', 'In Progress', 'Low', 80),
(9, 'Route Optimisation RL Agent', 'Reinforcement learning agent for delivery route planning.', 3000000, 4200000, '2027-01-15', 'Cancelled', 'Medium', 200);

INSERT INTO ProjectSkill (project_id, skill_id, importance) VALUES
(1,1,'Critical'),(1,6,'Required'),
(2,4,'Critical'),(2,2,'Required'),
(3,1,'Critical'),(3,6,'Required'),
(4,10,'Critical'),(4,1,'Required'),
(5,4,'Critical'),(5,6,'Required'),
(6,11,'Critical'),(6,1,'Required'),
(7,3,'Critical'),(7,1,'Required'),
(8,5,'Critical'),(8,12,'Required'),
(9,11,'Critical'),(9,6,'Required'),
(10,7,'Critical'),(10,1,'Required'),
(11,4,'Critical'),(11,6,'Required'),
(12,3,'Critical'),(12,5,'Required'),(12,12,'Required');

INSERT INTO ProjectSkill (project_id, skill_id, importance) VALUES
(13,3,'Critical'),(13,5,'Required'),
(14,9,'Critical'),(14,3,'Required'),
(15,4,'Critical'),(15,2,'Required'),
(16,4,'Critical'),(16,2,'Required'),
(17,3,'Critical'),(17,12,'Required'),
(18,11,'Critical'),(18,6,'Required'),
(19,5,'Critical'),(19,12,'Required'),
(20,7,'Critical'),(20,6,'Required');

INSERT INTO Proposal (project_id, freelancer_id, proposed_amount, cover_letter, estimated_days, status) VALUES
(1, 4, 1740000, 'I have built several churn models for SaaS companies using gradient boosting and survival analysis.', 25, 'Submitted'),
(1, 10, 1560000, 'Strong background in predictive analytics and time-series features for churn.', 22, 'Submitted'),
(2, 1, 3750000, 'Extensive experience with medical imaging CNNs and transfer learning.', 35, 'Submitted'),
(2, 5, 3960000, 'Published research in medical computer vision; can deliver a production-ready system.', 40, 'Under Review'),
(3, 4, 4350000, 'I have deployed real-time fraud systems for fintech clients.', 30, 'Accepted'),
(4, 7, 2160000, 'Specialized in recommendation engines for education platforms.', 28, 'Submitted'),
(5, 1, 4950000, 'Computer vision pipeline for retail analytics is one of my core strengths.', 45, 'Submitted'),
(5, 5, 4740000, 'Ready to implement multi-camera tracking and heatmaps.', 42, 'Submitted'),
(8, 9, 1860000, 'Delivered similar generative content tools for media clients.', 20, 'Accepted'),
(9, 10, 2340000, 'Time-series forecasting with external regressors is my specialty.', 28, 'Accepted'),
(12, 2, 1530000, 'Have fine-tuned several support chatbots using Llama and Mistral.', 18, 'Submitted'),
(12, 12, 1440000, 'Prompt engineering + RAG pipeline for technical support.', 16, 'Submitted'),
(7, 2, 2850000, 'NLP threat extraction with custom NER models.', 30, 'Submitted'),
(6, 10, 2550000, 'Satellite + tabular fusion models for agriculture.', 32, 'Under Review'),
(10, 8, 4050000, 'RL for energy optimization – I have prior industrial experience.', 40, 'Submitted');

INSERT INTO Proposal (project_id, freelancer_id, proposed_amount, cover_letter, estimated_days, status) VALUES
(13, 2, 2640000, 'Built clinical NLP summarisation pipelines using fine-tuned transformer models.', 40, 'Accepted'),
(13, 12, 2820000, 'LLM prompting and RAG approach for summarising medical notes.', 35, 'Rejected'),
(14, 6, 2070000, 'Speech recognition specialist with diarisation experience.', 40, 'Accepted'),
(14, 2, 2220000, 'Transformer-based ASR post-processing and punctuation restoration.', 38, 'Rejected'),
(15, 5, 3150000, 'Retail shelf analytics with real-time object detection.', 50, 'Accepted'),
(15, 1, 3300000, 'YOLO-based pipeline with edge deployment.', 45, 'Rejected'),
(16, 1, 2760000, 'CNN classifiers for agriculture imagery with transfer learning.', 50, 'Accepted'),
(16, 5, 2940000, 'Computer vision for field imagery with explainability maps.', 48, 'Rejected'),
(17, 12, 1620000, 'Fine-tuned text classifiers for phishing and spam detection.', 35, 'Accepted'),
(17, 2, 1770000, 'NLP threat classification with custom entity recognition.', 30, 'Rejected'),
(18, 10, 2160000, 'Forecasting with weather regressors and LSTM models.', 105, 'Accepted'),
(18, 4, 2370000, 'Forecasting pipeline with MLOps monitoring.', 100, 'Rejected'),
(19, 3, 1440000, 'Generative AI copy tools with brand-voice tuning.', 90, 'Accepted'),
(19, 9, 1560000, 'Prompt-engineered content generator with review workflow.', 85, 'Rejected'),
(20, 8, 3600000, 'Reinforcement learning for vehicle routing.', 60, 'Withdrawn');

INSERT INTO Assignment (project_id, freelancer_id, proposal_id, agreed_amount, start_date, expected_end_date, status) VALUES
(3, 4, 5, 4350000, '2026-11-15', '2026-12-20', 'Active'),
(8, 9, 9, 1860000, '2026-10-01', '2026-10-25', 'Completed'),
(9, 10, 10, 2340000, '2026-11-01', '2026-12-05', 'Active');

INSERT INTO Assignment (project_id, freelancer_id, proposal_id, agreed_amount, start_date, expected_end_date, actual_end_date, status) VALUES
(13, 2, 16, 2640000, '2026-06-01', '2026-07-10', '2026-07-12', 'Completed'),
(14, 6, 18, 2070000, '2026-06-15', '2026-07-25', '2026-07-27', 'Completed'),
(15, 5, 20, 3150000, '2026-07-01', '2026-08-20', '2026-08-22', 'Completed'),
(16, 1, 22, 2760000, '2026-07-10', '2026-08-30', '2026-09-01', 'Completed'),
(17, 12, 24, 1620000, '2026-08-01', '2026-09-05', '2026-09-07', 'Completed'),
(18, 10, 26, 2160000, '2026-09-01', '2026-12-20', NULL, 'Active'),
(19, 3, 28, 1440000, '2026-09-15', '2026-12-15', NULL, 'Active');

INSERT INTO Payment (assignment_id, amount, payment_date, payment_method, status, transaction_ref) VALUES
(1, 1500000.00, '2026-11-20', 'Bank Transfer', 'Completed', 'TXN-FN-001'),
(1, 1500000.00, '2026-12-01', 'Bank Transfer', 'Completed', 'TXN-FN-002'),
(2, 930000.00, '2026-10-10', 'PayPal', 'Completed', 'PP-88291'),
(2, 930000.00, '2026-10-28', 'PayPal', 'Completed', 'PP-88345'),
(3, 1170000.00, '2026-11-15', 'Stripe', 'Completed', 'ST-99102'),
(3, 600000.00, '2026-12-01', 'Stripe', 'Pending', 'ST-99220');

INSERT INTO Payment (assignment_id, amount, payment_date, payment_method, status, transaction_ref) VALUES
(4, 1320000.00, '2026-06-05', 'Bank Transfer', 'Completed', 'TXN-FN-101'),
(4, 1320000.00, '2026-07-12', 'Bank Transfer', 'Completed', 'TXN-FN-102'),
(5, 1035000.00, '2026-06-20', 'PayPal', 'Completed', 'PP-90110'),
(5, 1035000.00, '2026-07-27', 'PayPal', 'Completed', 'PP-90245'),
(6, 1575000.00, '2026-07-05', 'Stripe', 'Completed', 'ST-90311'),
(6, 1575000.00, '2026-08-22', 'Stripe', 'Completed', 'ST-90412'),
(7, 1380000.00, '2026-07-15', 'Credit Card', 'Completed', 'CC-70021'),
(7, 1380000.00, '2026-09-01', 'Credit Card', 'Completed', 'CC-70134'),
(8, 810000.00, '2026-08-05', 'Bank Transfer', 'Completed', 'TXN-FN-103'),
(8, 810000.00, '2026-09-07', 'Bank Transfer', 'Completed', 'TXN-FN-104'),
(9, 1080000.00, '2026-09-05', 'Stripe', 'Completed', 'ST-90560'),
(10, 720000.00, '2026-09-20', 'PayPal', 'Completed', 'PP-90688'),
(10, 720000.00, '2026-09-25', 'PayPal', 'Failed', 'PP-90701');

INSERT INTO Review (assignment_id, reviewer_type, rating, comment) VALUES
(2, 'Client', 5, 'Excellent work. The generative tool exceeded expectations and was delivered on time.'),
(2, 'Freelancer', 5, 'Great communication and clear requirements from the client.'),
(1, 'Client', 4, 'Solid fraud detection system. Minor delays in documentation but overall good.'),
(3, 'Client', 5, 'Accurate forecasts that are already improving our inventory decisions.');

INSERT INTO Review (assignment_id, reviewer_type, rating, comment) VALUES
(4, 'Client', 5, 'The summaries are accurate and saved our clinicians hours every week.'),
(4, 'Freelancer', 5, 'Very responsive client with clear medical terminology guidance.'),
(5, 'Client', 4, 'Good transcription accuracy; speaker labels needed one extra revision.'),
(5, 'Freelancer', 5, 'Smooth project and quick approvals.'),
(6, 'Client', 5, 'Detection works well across all our store layouts.'),
(6, 'Freelancer', 4, 'Great collaboration, camera data arrived a little late.'),
(7, 'Client', 4, 'Reliable classifier, documentation could be more detailed.'),
(8, 'Client', 5, 'Caught phishing emails our previous filter missed.'),
(8, 'Freelancer', 4, 'Clear requirements and fair feedback.');

INSERT INTO Admin (full_name, email, password_hash, role) VALUES
('System Administrator', 'admin@aifreelance.com', 'pbkdf2_sha256$100000$eb187d4f01ce4a52$87467ba8d098788645e3ce141e3beafac1ef5656a3c3eba20a72f965ec4e5b23', 'Admin'),
('Platform Manager', 'manager@aifreelance.com', 'pbkdf2_sha256$100000$bdbca0358fdff01f$041e69b2b356eec67e8fca3fbc5ff1278e4c2e437ee672a6231bc6630e155e74', 'Manager');

INSERT INTO Admin (full_name, email, password_hash, role, status) VALUES
('Nimali Perera', 'nimali@aifreelance.com', 'pbkdf2_sha256$100000$5f712bd2f1a65f68$e681f97d8f4e803327e69ccc3cf6b03c6cd975964394639492e1ff0eb9542e31', 'Admin', 'Active'),
('Kasun Fernando', 'kasun@aifreelance.com', 'pbkdf2_sha256$100000$ccda6edd2a28e90b$77c4a1c169a4495264e47378f1afc781e9f54bdad884e30ca96f661150ac8f88', 'Manager', 'Active'),
('Tharindu Silva', 'tharindu@aifreelance.com', 'pbkdf2_sha256$100000$1484947936d0ef41$55d7685387fda9c8ba3583b0cbc5a99567146a216c2ff06700e0ab557afc4e4b', 'Support', 'Active'),
('Ishara Jayawardena', 'ishara@aifreelance.com', 'pbkdf2_sha256$100000$d8127432c3edbdbb$75957aafc6acebd1b2016a90a34232429fac81eaa1d064ffec64e96ace46f2df', 'Support', 'Active'),
('Dilani Wickramasinghe', 'dilani@aifreelance.com', 'pbkdf2_sha256$100000$a5aaf00ca0565d44$eb200f1e7a003fd17ded03910d43a2d6c75ca6e4a273a766cd0132a045b93acb', 'Manager', 'Active'),
('Ruwan Gunasekara', 'ruwan@aifreelance.com', 'pbkdf2_sha256$100000$dec6da2e2dfbb12e$0681e40e67191289715ffb2e05e3374b226f2553bcd48c8bbf374b719176b79d', 'Support', 'Inactive'),
('Sachini Abeysekara', 'sachini@aifreelance.com', 'pbkdf2_sha256$100000$eb6f832beed16d1e$e844931d67a6249ea47bc24a63052f7225b551417feeb3eab0dc00d4eb13eb89', 'Admin', 'Active'),
('Chamara Bandara', 'chamara@aifreelance.com', 'pbkdf2_sha256$100000$c13de9cee463f749$f51a0ac2d95688cb3f4ebfb1598bc41f773329172ef7b3a079d0c04b758ccdef', 'Support', 'Active');
