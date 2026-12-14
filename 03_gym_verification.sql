USE GymManagementSystem;
SHOW TABLES;
-- Display members and their membership plans
SELECT m.Member_ID, CONCAT(m.First_Name,' ',m.Last_Name) AS Member_Name,
mp.Plan_Name, ms.Start_Date, ms.End_Date, ms.Membership_Status
FROM MEMBER m
JOIN MEMBERSHIP ms ON ms.Member_ID = m.Member_ID
JOIN MEMBERSHIP_PLAN mp ON mp.Plan_ID = ms.Plan_ID;
-- Display payments with member details
SELECT p.Payment_ID, m.First_Name, m.Last_Name, p.Amount,
p.Payment_Method, p.Payment_Status, p.Transaction_Reference
FROM PAYMENT p
JOIN MEMBERSHIP ms ON ms.Membership_ID = p.Membership_ID
JOIN MEMBER m ON m.Member_ID = ms.Member_ID;
-- Display workout plans, assigned trainer and exercises
SELECT wp.Workout_Plan_ID, wp.Plan_Name,
CONCAT(m.First_Name,' ',m.Last_Name) AS Member_Name,
CONCAT(t.First_Name,' ',t.Last_Name) AS Trainer_Name,
e.Exercise_Name, wpe.Sets, wpe.Repetitions
FROM WORKOUT_PLAN wp
JOIN MEMBER m ON m.Member_ID = wp.Member_ID
LEFT JOIN TRAINER t ON t.Trainer_ID = wp.Trainer_ID
JOIN WORKOUT_PLAN_EXERCISE wpe ON wpe.Workout_Plan_ID = wp.Workout_Plan_ID
JOIN EXERCISE e ON e.Exercise_ID = wpe.Exercise_ID
ORDER BY wp.Workout_Plan_ID, wpe.Plan_Exercise_ID;
-- Display attendance records
SELECT a.Attendance_ID, m.First_Name, m.Last_Name,
a.Check_In_Date, a.Check_In_Time, a.Check_Out_Time, a.Attendance_Status
FROM ATTENDANCE a
JOIN MEMBER m ON m.Member_ID = a.Member_ID;
-- Display equipment and maintenance history
SELECT e.Equipment_Name, e.Equipment_Status,
em.Maintenance_Date, em.Maintenance_Type, em.Cost, em.Maintenance_Status
FROM EQUIPMENT e
LEFT JOIN EQUIPMENT_MAINTENANCE em ON em.Equipment_ID = e.Equipment_ID;
-- Verify table structures
DESCRIBE MEMBER;
DESCRIBE MEMBERSHIP;
DESCRIBE WORKOUT_PLAN_EXERCISE;
-- Verify foreign-key relationships
SELECT TABLE_NAME, COLUMN_NAME, CONSTRAINT_NAME,
REFERENCED_TABLE_NAME, REFERENCED_COLUMN_NAME
FROM INFORMATION_SCHEMA.KEY_COLUMN_USAGE
WHERE TABLE_SCHEMA = 'GymManagementSystem'
AND REFERENCED_TABLE_NAME IS NOT NULL
ORDER BY TABLE_NAME, COLUMN_NAME;
