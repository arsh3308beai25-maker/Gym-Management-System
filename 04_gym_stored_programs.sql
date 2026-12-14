USE GymManagementSystem;
DELIMITER $$
-- Cursor 1: expire outdated active memberships
CREATE PROCEDURE sp_expire_memberships(IN p_date DATE, OUT p_count INT)
BEGIN
 DECLARE done INT DEFAULT 0;
 DECLARE v_id INT;
 DECLARE cur CURSOR FOR SELECT Membership_ID FROM MEMBERSHIP WHERE Membership_Status='Active' AND End_Date<p_date;
 DECLARE CONTINUE HANDLER FOR NOT FOUND SET done=1;
 DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;
 IF p_date IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Date is required'; END IF;
 SET p_count=0;
 START TRANSACTION;
 OPEN cur;
 read_loop: LOOP
  FETCH cur INTO v_id;
  IF done=1 THEN LEAVE read_loop; END IF;
  UPDATE MEMBERSHIP SET Membership_Status='Expired' WHERE Membership_ID=v_id AND Membership_Status='Active' AND End_Date<p_date;
  SET p_count=p_count+ROW_COUNT();
 END LOOP;
 CLOSE cur;
 COMMIT;
END$$
-- Cursor 2: member payment summary
CREATE PROCEDURE sp_member_payment_report()
BEGIN
 DECLARE done INT DEFAULT 0;
 DECLARE v_id INT;
 DECLARE v_name VARCHAR(121);
 DECLARE v_total DECIMAL(16,2);
 DECLARE cur CURSOR FOR SELECT Member_ID, CONCAT(First_Name,' ',Last_Name) FROM MEMBER ORDER BY Member_ID;
 DECLARE CONTINUE HANDLER FOR NOT FOUND SET done=1;
 DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN DROP TEMPORARY TABLE IF EXISTS tmp_gym_payments; RESIGNAL; END;
 DROP TEMPORARY TABLE IF EXISTS tmp_gym_payments;
 CREATE TEMPORARY TABLE tmp_gym_payments(Member_ID INT, Member_Name VARCHAR(121), Total_Paid DECIMAL(16,2));
 OPEN cur;
 read_loop: LOOP
  FETCH cur INTO v_id,v_name;
  IF done=1 THEN LEAVE read_loop; END IF;
  SELECT COALESCE(SUM(p.Amount),0) INTO v_total FROM PAYMENT p JOIN MEMBERSHIP m ON p.Membership_ID=m.Membership_ID WHERE m.Member_ID=v_id AND p.Payment_Status='Completed';
  INSERT INTO tmp_gym_payments VALUES(v_id,v_name,v_total);
 END LOOP;
 CLOSE cur;
 SELECT * FROM tmp_gym_payments ORDER BY Member_ID;
 DROP TEMPORARY TABLE tmp_gym_payments;
END$$
-- Function 1: completed membership payments
CREATE FUNCTION fn_membership_paid(p_id INT) RETURNS DECIMAL(16,2)
NOT DETERMINISTIC READS SQL DATA
BEGIN
 DECLARE v_total DECIMAL(16,2);
 IF NOT EXISTS(SELECT 1 FROM MEMBERSHIP WHERE Membership_ID=p_id) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Membership does not exist'; END IF;
 SELECT COALESCE(SUM(Amount),0) INTO v_total FROM PAYMENT WHERE Membership_ID=p_id AND Payment_Status='Completed';
 RETURN v_total;
END$$
-- Function 2: active membership on a specified date
CREATE FUNCTION fn_member_active(p_id INT,p_date DATE) RETURNS INT
NOT DETERMINISTIC READS SQL DATA
BEGIN
 IF p_date IS NULL OR NOT EXISTS(SELECT 1 FROM MEMBER WHERE Member_ID=p_id) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Valid member and date required'; END IF;
 RETURN EXISTS(SELECT 1 FROM MEMBERSHIP WHERE Member_ID=p_id AND Membership_Status='Active' AND p_date BETWEEN Start_Date AND End_Date);
END$$
-- Procedure 1: enroll a member using an active plan
CREATE PROCEDURE sp_enroll_member(IN p_member INT, IN p_plan INT, IN p_start DATE, OUT p_id INT)
BEGIN
 DECLARE v_months INT;
 DECLARE missing INT DEFAULT 0;
 DECLARE CONTINUE HANDLER FOR NOT FOUND SET missing=1;
 DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; SET p_id=NULL; RESIGNAL; END;
 SET p_id=NULL;
 START TRANSACTION;
 IF p_start IS NULL OR NOT EXISTS(SELECT 1 FROM MEMBER WHERE Member_ID=p_member) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Valid member and start date required'; END IF;
 SELECT Duration_Months INTO v_months FROM MEMBERSHIP_PLAN WHERE Plan_ID=p_plan AND Plan_Status='Active';
 IF missing=1 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Active plan not found'; END IF;
 INSERT INTO MEMBERSHIP(Member_ID,Plan_ID,Start_Date,End_Date,Membership_Status,Join_Date) VALUES(p_member,p_plan,p_start,DATE_SUB(DATE_ADD(p_start,INTERVAL v_months MONTH),INTERVAL 1 DAY),'Active',p_start);
 SET p_id=LAST_INSERT_ID();
 COMMIT;
END$$
-- Procedure 2: record a completed payment
CREATE PROCEDURE sp_record_payment(IN p_id INT,IN p_amount DECIMAL(10,2),IN p_method VARCHAR(10),IN p_ref VARCHAR(120))
BEGIN
 DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;
 START TRANSACTION;
 IF p_amount IS NULL OR p_amount<0 OR p_method IS NULL OR p_method NOT IN ('Cash','Card','UPI') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Invalid payment details'; END IF;
 IF NOT EXISTS(SELECT 1 FROM MEMBERSHIP WHERE Membership_ID=p_id) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Membership does not exist'; END IF;
 INSERT INTO PAYMENT(Membership_ID,Payment_Date,Payment_Time,Amount,Payment_Method,Payment_Status,Transaction_Reference) VALUES(p_id,CURDATE(),CURTIME(),p_amount,p_method,'Completed',p_ref);
 COMMIT;
END$$
-- Trigger 1: validate new attendance against membership dates and status
CREATE TRIGGER trg_attendance_validate BEFORE INSERT ON ATTENDANCE FOR EACH ROW
BEGIN
 IF NOT EXISTS(SELECT 1 FROM MEMBERSHIP WHERE Member_ID=NEW.Member_ID AND Membership_Status='Active' AND NEW.Check_In_Date BETWEEN Start_Date AND End_Date) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='No active membership for attendance date'; END IF;
END$$
-- Trigger 2: prevent equipment being made available during maintenance
CREATE TRIGGER trg_equipment_validate BEFORE UPDATE ON EQUIPMENT FOR EACH ROW
BEGIN
 IF NEW.Equipment_Status IN ('Available','In_Use') AND EXISTS(SELECT 1 FROM EQUIPMENT_MAINTENANCE WHERE Equipment_ID=NEW.Equipment_ID AND Maintenance_Status='In_Progress') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Equipment maintenance is in progress'; END IF;
END$$
DELIMITER ;
