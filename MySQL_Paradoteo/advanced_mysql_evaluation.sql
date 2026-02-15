
-- ADVANCED ΑΞΙΟΛΟΓΗΣΗ MySQL/MariaDB

-- Επέκταση βάσης δεδομένων hotel_booking
USE hotel_booking;

-- 1. Προσθήκη πεδίου description στα hotels για Full Text Search
ALTER TABLE hotels ADD description TEXT;
ALTER TABLE hotels ADD FULLTEXT(description);

-- 2. Πίνακας waiting_list για λίστα αναμονής
CREATE TABLE waiting_list (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    room_id INT NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id),
    FOREIGN KEY (room_id) REFERENCES rooms(id)
);

-- 3. Πίνακας notifications για ενημερώσεις
CREATE TABLE notifications (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    message TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 4. Trigger: αν διαγραφεί κράτηση -> ειδοποίηση στους ενδιαφερόμενους
DELIMITER $$
CREATE TRIGGER after_booking_delete
AFTER DELETE ON bookings
FOR EACH ROW
BEGIN
    INSERT INTO notifications (user_id, message)
    SELECT user_id, CONCAT('Room ', OLD.room_id, ' became available from ', OLD.start_date)
    FROM waiting_list
    WHERE room_id = OLD.room_id
      AND start_date <= OLD.start_date
      AND end_date >= OLD.end_date;
END$$
DELIMITER ;

-- 5. Πίνακας logs για ενέργειες (κρατήσεις, ακυρώσεις κλπ)
CREATE TABLE booking_logs (
    id INT AUTO_INCREMENT PRIMARY KEY,
    booking_id INT,
    user_id INT,
    room_id INT,
    action VARCHAR(50),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 6. Trigger: log σε κάθε νέα κράτηση
DELIMITER $$
CREATE TRIGGER after_booking_insert
AFTER INSERT ON bookings
FOR EACH ROW
BEGIN
    INSERT INTO booking_logs (booking_id, user_id, room_id, action)
    VALUES (NEW.id, NEW.user_id, NEW.room_id, 'created');
END$$
DELIMITER ;

-- 7. Πίνακας συγκεντρωτικών κρατήσεων ανά ξενοδοχείο/μήνα
CREATE TABLE monthly_booking_summary (
    id INT AUTO_INCREMENT PRIMARY KEY,
    hotel_id INT,
    `year_month` CHAR(7), -- μορφή YYYY-MM
    total_bookings INT DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(hotel_id, `year_month`)
);

-- 8. Procedure: Ενημέρωση συγκεντρωτικών
DELIMITER $$
CREATE PROCEDURE update_monthly_summary()
BEGIN
    INSERT INTO monthly_booking_summary (hotel_id, `year_month`, total_bookings)
    SELECT h.id, DATE_FORMAT(b.start_date, '%Y-%m'), COUNT(*)
    FROM bookings b
    JOIN rooms r ON b.room_id = r.id
    JOIN hotels h ON r.hotel_id = h.id
    GROUP BY h.id, DATE_FORMAT(b.start_date, '%Y-%m')
    ON DUPLICATE KEY UPDATE total_bookings = VALUES(total_bookings);
    COMMIT;
END$$
DELIMITER ;


-- === ΕΠΕΚΤΑΣΗ === --

-- 9. Stored Procedure με Transaction και SELECT FOR UPDATE
DELIMITER $$
CREATE PROCEDURE make_safe_booking(
    IN p_user_id INT,
    IN p_room_id INT,
    IN p_start_date DATE,
    IN p_end_date DATE
)
BEGIN
    DECLARE conflict_count INT DEFAULT 0;

    START TRANSACTION;

    -- Κλείδωμα του δωματίου
    SELECT COUNT(*) INTO conflict_count
    FROM bookings
    WHERE room_id = p_room_id
      AND (
            (p_start_date BETWEEN start_date AND end_date)
         OR (p_end_date BETWEEN start_date AND end_date)
         OR (start_date BETWEEN p_start_date AND p_end_date)
         OR (end_date BETWEEN p_start_date AND p_end_date)
      )
    FOR UPDATE;

    IF conflict_count = 0 THEN
        INSERT INTO bookings (user_id, room_id, start_date, end_date)
        VALUES (p_user_id, p_room_id, p_start_date, p_end_date);
        COMMIT;
    ELSE
        ROLLBACK;
    END IF;
END$$
DELIMITER ;

-- 10. Προσομοίωση φόρτου: Δημιουργία random κρατήσεων (1000 εγγραφές)
-- Δημιουργούμε temporary procedure για benchmarking

DELIMITER $$
CREATE PROCEDURE simulate_load()
BEGIN
    DECLARE i INT DEFAULT 0;
    DECLARE rnd_user INT;
    DECLARE rnd_room INT;
    DECLARE start_date DATE;
    DECLARE end_date DATE;

    WHILE i < 1000 DO
        SET rnd_user = FLOOR(1 + (RAND() * 2));
        SET rnd_room = FLOOR(1 + (RAND() * 3));
        SET start_date = DATE_ADD('2025-07-01', INTERVAL FLOOR(RAND() * 20) DAY);
        SET end_date = DATE_ADD(start_date, INTERVAL FLOOR(1 + RAND() * 5) DAY);

        INSERT INTO bookings (user_id, room_id, start_date, end_date)
        VALUES (rnd_user, rnd_room, start_date, end_date);
        
        SET i = i + 1;
    END WHILE;
    COMMIT;
END$$
DELIMITER ;

-- 11. View: KPI ανά ξενοδοχείο
CREATE OR REPLACE VIEW hotel_kpi AS
SELECT
    h.id AS hotel_id,
    h.name AS hotel_name,
    COUNT(b.id) AS total_bookings,
    ROUND(AVG(DATEDIFF(b.end_date, b.start_date)), 2) AS avg_stay_duration,
    COUNT(DISTINCT b.user_id) AS unique_customers
FROM hotels h
JOIN rooms r ON r.hotel_id = h.id
LEFT JOIN bookings b ON b.room_id = r.id
GROUP BY h.id;

-- 12. View: Κρατήσεις χρήστη σήμερα
CREATE OR REPLACE VIEW todays_user_bookings AS
SELECT
    u.full_name,
    r.room_number,
    h.name AS hotel_name,
    b.start_date,
    b.end_date
FROM bookings b
JOIN users u ON b.user_id = u.id
JOIN rooms r ON b.room_id = r.id
JOIN hotels h ON r.hotel_id = h.id
WHERE CURDATE() BETWEEN b.start_date AND b.end_date;
