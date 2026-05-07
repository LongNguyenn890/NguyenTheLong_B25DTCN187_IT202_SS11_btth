DELIMITER //
create procedure ProcessPrescription(
    in p_medicine_id int,
	in p_quantity int, 
    in p_patient_id int,
    in p_discount_code varchar(15)
)
BEGIN
	DECLARE v_stock int;
    DECLARE v_price decimal(10,2);
    DECLARE v_total decimal(10,2);
    
	SELECT stock INTO v_stock FROM medicines WHERE medicine_id = p_medicine_id;
    
    IF v_stock < p_quantity
		THEN SELECT 'Thất bại: Kho không đủ thuốc';
	ELSE 
		UPDATE medicines
        SET stock = stock - p_quantity
        WHERE medicine_id = p_medicine_id;
        
        SELECT price INTO v_price
        FROM medicines
        WHERE medicine_id = p_medicine_id;
        
        SET v_total = v_price * p_quantity;
        
        IF p_discount_code = 'NV-RIKKEI'
			THEN SET v_total = v_total * 0.5;
		ELSE 
			SET v_total = v_total;
		END IF;
        
        UPDATE patient_invoices
        SET total_due = total_due + v_total
        WHERE patient_id = p_patient_id;
        
        SELECT 'Thành công: Đã xử lý đơn thuốc';
        
	END IF;
END
// DELIMITER ;

CALL ProcessPrescription(1, 10, 2, '');
CALL ProcessPrescription(1, 10, 3, 'NV-RIKKEI');
CALL ProcessPrescription(2, 10, 2, '');