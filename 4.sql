CREATE DATABASE d;
USE d;
DELIMITER //
CREATE PROCEDURE GetPatientDebt(
    IN p_patient_id INT,
    IN p_phone VARCHAR(15),
    OUT p_total_debt DECIMAL(15,2),
    OUT p_message VARCHAR(100)
)
BEGIN
    SET p_total_debt = 0;
    IF p_patient_id IS NULL AND (p_phone IS NULL OR p_phone = '') THEN
        SET p_message = 'Lỗi: Vui lòng nhập ID hoặc Số điện thoại để tra cứu';
    ELSE
        IF p_patient_id IS NOT NULL THEN
            SELECT total_debt INTO p_total_debt 
            FROM Patients 
            WHERE patient_id = p_patient_id;
        ELSE
            SELECT total_debt INTO p_total_debt 
            FROM Patients 
            WHERE phone_number = p_phone;
        END IF;
        IF NOT EXISTS (SELECT 1 FROM Patients WHERE patient_id = p_patient_id OR phone_number = p_phone) THEN
            SET p_total_debt = 0;
            SET p_message = 'Thông báo: Không tìm thấy bệnh nhân';
        ELSE
            SET p_message = 'Tra cứu thành công';
        END IF;
    END IF;
END 
// DELIMITER ;
SET @debt = 0;
SET @msg = '';
-- 1 Chỉ truyền ID 
CALL GetPatientDebt(10, NULL, @debt, @msg);
SELECT @debt AS SoNo, @msg AS TrangThai;
-- 2 Chỉ truyền Phone 
CALL GetPatientDebt(NULL, '0905123456', @debt, @msg);
SELECT @debt AS SoNo, @msg AS TrangThai;
-- 3 Truyền NULL cả 2 
CALL GetPatientDebt(NULL, NULL, @debt, @msg);
SELECT @debt AS SoNo, @msg AS TrangThai;
-- 4 Truyền dữ liệu không tồn tại
CALL GetPatientDebt(99999, '0000000000', @debt, @msg);
SELECT @debt AS SoNo, @msg AS TrangThai;