-- =========================================
-- ALTRODAV TECHNOLOGIES
-- Data Analyst Technical Assessment
-- PostgreSQL SQL Queries & Analytics
-- =========================================


-- =========================================
-- Database Schema Creation
-- =========================================

-- Colleges table
CREATE TABLE colleges (
    college_id SERIAL PRIMARY KEY,
    college_name VARCHAR(100)
);

-- Students table
CREATE TABLE students (
    student_id SERIAL PRIMARY KEY,
    student_name VARCHAR(100),
    college_id INT REFERENCES colleges(college_id),
    join_date DATE
);

-- Aptitude progress table
CREATE TABLE aptitude_progress (
    progress_id SERIAL PRIMARY KEY,
    student_id INT REFERENCES students(student_id),
    level INT,
    completed_at DATE
);

-- Assessments table
CREATE TABLE assessments (
    assessment_id SERIAL PRIMARY KEY,
    student_id INT REFERENCES students(student_id),
    track_name VARCHAR(100),
    status VARCHAR(20)
);

-- Activity logs table
CREATE TABLE activity_logs (
    activity_id SERIAL PRIMARY KEY,
    student_id INT REFERENCES students(student_id),
    login_date DATE
);

-- Skills table
CREATE TABLE skills (
    skill_id SERIAL PRIMARY KEY,
    skill_name VARCHAR(100)
);

-- Skill completion table
CREATE TABLE skill_completion (
    completion_id SERIAL PRIMARY KEY,
    student_id INT REFERENCES students(student_id),
    skill_id INT REFERENCES skills(skill_id),
    completed BOOLEAN
);

-- Placements table
CREATE TABLE placements (
    placement_id SERIAL PRIMARY KEY,
    student_id INT REFERENCES students(student_id),
    placed BOOLEAN
);


-- =========================================
-- Sample Data Insertion
-- =========================================

-- Insert colleges
INSERT INTO colleges (college_name)
VALUES
('ABC Engineering College'),
('XYZ Institute'),
('Global Tech University');

-- Insert students
INSERT INTO students (student_name, college_id, join_date)
VALUES
('Rahul', 1, '2025-01-01'),
('Ananya', 1, '2025-01-05'),
('Kiran', 2, '2025-01-03'),
('Sneha', 3, '2025-01-04');

-- Insert aptitude progress
INSERT INTO aptitude_progress (student_id, level, completed_at)
VALUES
(1, 50, '2025-02-01'),
(2, 50, '2025-02-10'),
(3, 50, '2025-01-25'),
(4, 50, '2025-03-01');

-- Insert assessments
INSERT INTO assessments (student_id, track_name, status)
VALUES
(1, 'SQL Basics', 'pass'),
(2, 'SQL Basics', 'fail'),
(3, 'Python Track', 'fail'),
(4, 'Python Track', 'fail');

-- Insert activity logs
INSERT INTO activity_logs (student_id, login_date)
VALUES
(1, '2025-01-01'),
(1, '2025-01-02'),
(1, '2025-01-03'),
(1, '2025-01-04'),
(1, '2025-01-05'),
(1, '2025-01-06'),
(1, '2025-01-07');

-- Insert skills
INSERT INTO skills (skill_name)
VALUES
('SQL'),
('Python'),
('Power BI');

-- Insert skill completion
INSERT INTO skill_completion (student_id, skill_id, completed)
VALUES
(1, 1, TRUE),
(2, 1, TRUE),
(3, 2, TRUE),
(4, 3, FALSE);

-- Insert placements
INSERT INTO placements (student_id, placed)
VALUES
(1, TRUE),
(2, FALSE),
(3, TRUE),
(4, FALSE);


-- =========================================
-- Q1 Average Time to Reach Level 50 by College
-- =========================================

SELECT
    c.college_name,
    ROUND(
        AVG(a50.completed_at - s.join_date),
        2
    ) AS avg_days_to_level_50
FROM students s
JOIN colleges c
    ON s.college_id = c.college_id
JOIN aptitude_progress a50
    ON s.student_id = a50.student_id
WHERE a50.level = 50
GROUP BY c.college_name
ORDER BY avg_days_to_level_50;


-- =========================================
-- Q2 Tracks with Fail Rate Greater Than 40%
-- =========================================

SELECT
    track_name,
    ROUND(
        100.0 * SUM(CASE WHEN status = 'fail' THEN 1 ELSE 0 END)
        / COUNT(*),
        2
    ) AS fail_rate
FROM assessments
GROUP BY track_name
HAVING
    100.0 * SUM(CASE WHEN status = 'fail' THEN 1 ELSE 0 END)
    / COUNT(*) > 40
ORDER BY fail_rate DESC;


-- =========================================
-- Q3 Students with 7+ Day Active Streak
-- =========================================

WITH streaks AS (
    SELECT
        student_id,
        login_date,
        login_date - INTERVAL '1 day' * ROW_NUMBER()
        OVER (
            PARTITION BY student_id
            ORDER BY login_date
        ) AS grp
    FROM activity_logs
),
grouped AS (
    SELECT
        student_id,
        COUNT(*) AS streak_length
    FROM streaks
    GROUP BY student_id, grp
)
SELECT
    COUNT(DISTINCT student_id) AS students_with_7day_streak
FROM grouped
WHERE streak_length >= 7;


-- =========================================
-- Q4 Skill Completion Rate
-- =========================================

SELECT
    sk.skill_name,
    ROUND(
        100.0 * COUNT(DISTINCT sc.student_id)
        / (SELECT COUNT(*) FROM students),
        2
    ) AS completion_rate
FROM skills sk
JOIN skill_completion sc
    ON sk.skill_id = sc.skill_id
WHERE sc.completed = TRUE
GROUP BY sk.skill_name
ORDER BY completion_rate DESC;


-- =========================================
-- Q5 Top 10 Colleges by Placement Rate
-- =========================================

SELECT
    c.college_name,
    ROUND(
        100.0 * SUM(CASE WHEN p.placed = TRUE THEN 1 ELSE 0 END)
        / COUNT(*),
        2
    ) AS placement_rate
FROM colleges c
JOIN students s
    ON c.college_id = s.college_id
JOIN placements p
    ON s.student_id = p.student_id
GROUP BY c.college_name
ORDER BY placement_rate DESC
LIMIT 10;