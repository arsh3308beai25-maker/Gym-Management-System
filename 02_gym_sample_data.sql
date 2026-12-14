USE GymManagementSystem;
-- Run once after tables.
USE GymManagementSystem;
INSERT INTO MEMBER
(Member_ID,First_Name,Last_Name,Email,Phone,Date_of_Birth,Gender,Street,City,State,Postal_Code,Registration_Date,Emergency_Contact)
VALUES
(1,'Aarav','Sharma','aarav@example.com','9876500001','2002-04-12','Male','Model Town','Rajpura','Punjab','140401','2026-10-01','Neha Sharma'),
(2,'Isha','Verma','isha@example.com','9876500002','2003-08-20','Female','Green Avenue','Patiala','Punjab','147001','2026-10-05','Rohit Verma');
INSERT INTO MEMBERSHIP_PLAN
(Plan_ID,Plan_Name,Duration_Months,Fee,Description,Plan_Status)
VALUES
(1,'Monthly',1,1200.00,'One month gym access','Active'),
(2,'Quarterly',3,3200.00,'Three month gym access','Active');
INSERT INTO TRAINER
(Trainer_ID,First_Name,Last_Name,Phone,Email,Specialization,Hire_Date,Employment_Status)
VALUES
(1,'Kabir','Singh','9876511111','kabir@example.com','Strength Training','2024-01-10','Active');
INSERT INTO MEMBERSHIP
(Membership_ID,Member_ID,Plan_ID,Start_Date,End_Date,Membership_Status,Join_Date)
VALUES
(1,1,1,'2026-10-01','2026-10-31','Active','2026-10-01'),
(2,2,2,'2026-10-05','2027-01-04','Active','2026-10-05');
INSERT INTO TRAINER_ASSIGNMENT
(Assignment_ID,Trainer_ID,Member_ID,Start_Date,End_Date,Assignment_Status)
VALUES (1,1,1,'2026-10-02',NULL,'Active');
INSERT INTO ATTENDANCE
(Attendance_ID,Member_ID,Check_In_Date,Check_In_Time,Check_Out_Time,Attendance_Status)
VALUES
(1,1,'2026-11-10','08:15:00','09:30:00','Present'),
(2,2,'2026-11-10','09:00:00','10:00:00','Present');
INSERT INTO WORKOUT_PLAN
(Workout_Plan_ID,Member_ID,Trainer_ID,Plan_Name,Created_Date,Goal,Plan_Status)
VALUES
(1,1,1,'Beginner Strength','2026-10-02','Improve overall strength','Active'),
(2,2,NULL,'General Fitness','2026-10-06','Improve fitness','Active');
INSERT INTO EXERCISE
(Exercise_ID,Exercise_Name,Muscle_Group,Description,Difficulty_Level)
VALUES
(1,'Bench Press','Chest','Barbell chest press','Intermediate'),
(2,'Lat Pulldown','Back','Cable pulling exercise','Beginner');
INSERT INTO WORKOUT_PLAN_EXERCISE
(Plan_Exercise_ID,Workout_Plan_ID,Exercise_ID,Sets,Repetitions,Duration_Minutes,Rest_Seconds,Notes)
VALUES
(1,1,1,3,'8-10',NULL,90,'Maintain controlled form'),
(2,1,2,3,'10-12',NULL,60,'Full range of motion'),
(3,2,2,2,'12',NULL,60,'Light starting load');
INSERT INTO PAYMENT
(Payment_ID,Membership_ID,Payment_Date,Payment_Time,Amount,Payment_Method,Payment_Status,Transaction_Reference)
VALUES
(1,1,'2026-10-01','10:30:00',1200.00,'UPI','Completed','TXN-GYM-001'),
(2,2,'2026-10-05','11:15:00',3200.00,'Card','Completed','TXN-GYM-002');
INSERT INTO EQUIPMENT
(Equipment_ID,Equipment_Name,Equipment_Type,Purchase_Date,Location,Equipment_Status)
VALUES
(1,'Treadmill A','Cardio','2025-01-15','Cardio Zone','Available');
INSERT INTO EQUIPMENT_MAINTENANCE
(Maintenance_ID,Equipment_ID,Maintenance_Date,Maintenance_Type,Cost,Description,Maintenance_Status)
VALUES
(1,1,'2026-11-01','Preventive Service',1500.00,'Belt inspection and lubrication','Completed');

