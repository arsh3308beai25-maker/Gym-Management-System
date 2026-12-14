USE GymManagementSystem;

START TRANSACTION;

UPDATE EQUIPMENT
SET Equipment_Status = 'Under_Maintenance'
WHERE Equipment_ID = 1;

INSERT INTO EQUIPMENT_MAINTENANCE
(Equipment_ID, Maintenance_Date, Maintenance_Type,
 Cost, Maintenance_Status)
VALUES (1, '2026-12-13', 'Inspection', 0, 'In_Progress');


UPDATE EQUIPMENT
SET Equipment_Status = 'Available'
WHERE Equipment_ID = 1;
ROLLBACK;