USE GymManagementSystem;
-- Run blocks individually, once. These demos add/change records.
CALL sp_member_payment_report();
SELECT fn_membership_paid(1) AS Total_Paid;
SELECT fn_member_active(2,'2026-12-13') AS Is_Active;
CALL sp_expire_memberships('2026-12-13',@expired);
SELECT @expired AS Expired_Count;
SELECT * FROM MEMBERSHIP;
CALL sp_enroll_member(1,1,'2026-12-13',@new_id);
SELECT @new_id AS New_Membership_ID;
CALL sp_record_payment(@new_id,1200,'UPI','TXN-GYM-DEMO-003');
SELECT * FROM PAYMENT;
INSERT INTO ATTENDANCE(Member_ID,Check_In_Date,Check_In_Time,Attendance_Status) VALUES(2,'2026-12-13','09:00:00','Present');
SELECT * FROM ATTENDANCE;
-- Trigger 2 demonstration, reversible
START TRANSACTION;
UPDATE EQUIPMENT SET Equipment_Status='Under_Maintenance' WHERE Equipment_ID=1;
INSERT INTO EQUIPMENT_MAINTENANCE(Equipment_ID,Maintenance_Date,Maintenance_Type,Cost,Maintenance_Status) VALUES(1,'2026-12-13','Inspection',0,'In_Progress');
SELECT * FROM EQUIPMENT;
-- Execute next line alone: expected error 1644.
-- UPDATE EQUIPMENT SET Equipment_Status='Available' WHERE Equipment_ID=1;
ROLLBACK;
-- Negative tests: uncomment and run individually; expected errors.
-- INSERT INTO ATTENDANCE(Member_ID,Check_In_Date,Check_In_Time,Attendance_Status) VALUES(2,'2028-01-01','09:00:00','Present');
-- CALL sp_record_payment(1,-100,'Cash','INVALID');
-- INSERT INTO MEMBER(Member_ID,First_Name,Last_Name,Registration_Date) VALUES(1,'Duplicate','Member','2026-11-12');
-- INSERT INTO ATTENDANCE(Member_ID,Check_In_Date,Check_In_Time,Attendance_Status) VALUES(999,'2026-11-12','08:00:00','Present'); -- FK test should be run BEFORE installing trigger
-- INSERT INTO MEMBERSHIP_PLAN(Plan_Name,Duration_Months,Fee,Plan_Status) VALUES('Invalid Plan',1,-100,'Active');
-- INSERT INTO EXERCISE(Exercise_Name,Muscle_Group) VALUES('Bench Press','Chest');
