-- Data demo untuk presentasi/testing SencyWeb
-- Akun demo: username = demo_anindya | password = Sency1234!

USE sency_db;

INSERT INTO users (username, password_hash, salt)
VALUES (
    'demo_anindya',
    'QcHIpzG/aeVO9KVHUtc7P0dDD9rrk7uGKOF6OH42yiE=',
    'D9+WXY7oknxW9IQB3Az1Rg=='
);

SET @demo_uid = LAST_INSERT_ID();

INSERT INTO cycles (user_id, start_date, bleeding_days, flow_level) VALUES
(@demo_uid, '2026-07-17', 5, 'MEDIUM'),
(@demo_uid, '2026-08-14', 4, 'LIGHT'),
(@demo_uid, '2026-09-12', 5, 'MEDIUM'),
(@demo_uid, '2026-10-10', 5, 'HEAVY'),
(@demo_uid, '2026-11-09', 5, 'MEDIUM');

INSERT INTO symptoms (user_id, log_date, symptom_type, severity, mood) VALUES
(@demo_uid, '2026-11-09', 'CRAMPS', 4, 'SAD'),
(@demo_uid, '2026-11-09', 'FATIGUE', 3, 'NEUTRAL'),
(@demo_uid, '2026-11-10', 'HEADACHE', 2, 'NEUTRAL'),
(@demo_uid, '2026-11-18', 'BLOATING', 2, 'HAPPY');
