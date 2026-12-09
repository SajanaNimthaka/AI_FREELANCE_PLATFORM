-- Member 2: AI Skills + AI Services
USE ai_freelance_platform;
GO

INSERT INTO AISkill (skill_name, category, description) VALUES
(N'Machine Learning', N'Machine Learning', N'Supervised and unsupervised learning algorithms'),
(N'Deep Learning', N'Machine Learning', N'Neural networks, CNNs, RNNs, Transformers'),
(N'Data Analytics', N'Data Science', N'Statistical analysis, visualization, BI'),
(N'Reinforcement Learning', N'Machine Learning', N'Q-learning, policy gradients, RLHF'),
(N'MLOps', N'Engineering', N'Model deployment, monitoring, CI/CD for ML'),
(N'Speech Recognition', N'NLP', N'ASR, TTS, voice interfaces'),
(N'Recommendation Systems', N'Machine Learning', N'Collaborative filtering, content-based recommenders'),
INSERT INTO AIService (service_name, description, typical_duration_days, base_price) VALUES
