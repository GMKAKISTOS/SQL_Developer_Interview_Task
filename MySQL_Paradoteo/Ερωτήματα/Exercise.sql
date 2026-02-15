-- πρέπει να τρέξουμε το hotel_booking_evaluation.sql αρχείο πρώτα 
-- και στην συνέχεια να τρέξουμε και το advanced_mysql_evaluation.sql αρχείο για να τρέχουνε τα παρακάτω queries.
CALL simulate_load(); -- πρέπει να τρέξουμε την συγκεκριμένη procedure για να δούμε το κάθε ερώτημα παρακάτω.
CALL update_monthly_summary(); -- πρέπει να τρέξουμε την συγκεκριμένη procedure για να δούμε το τρίτο ερώτημα.
-- FIRST QUESTION
SELECT r.id, r.hotel_id, r.room_number, r.capacity, c.name, b.start_date, b.end_date 
FROM rooms r 
INNER JOIN hotels h ON r.hotel_id = h.id 
INNER JOIN cities c ON h.city_id = c.id 
LEFT JOIN bookings b ON r.id = b.room_id
WHERE c.name = 'Athens' 
AND NOT EXISTS (SELECT * FROM bookings b1 WHERE b1.room_id = r.id AND b1.start_date >= '2025-07-01' AND b1.end_date <= '2025-07-10');
-- ή αλλιώς
SELECT r.id, r.hotel_id, r.room_number, r.capacity, c.name, b.start_date, b.end_date 
FROM rooms r 
INNER JOIN hotels h ON r.hotel_id = h.id 
INNER JOIN cities c ON h.city_id = c.id 
LEFT JOIN bookings b ON r.id = b.room_id
WHERE c.name = 'Athens' 
AND r.id NOT IN (SELECT room_id FROM bookings WHERE start_date >= '2025-07-01' AND end_date <= '2025-07-10');
-- SECOND QUESTION
SELECT IF(COUNT(b.room_id) = 0, 'Available', 'Not Available') AS status 
FROM rooms r 
INNER JOIN hotels h ON r.hotel_id = h.id 
INNER JOIN cities c ON h.city_id = c.id 
INNER JOIN bookings b ON r.id = b.room_id
WHERE b.room_id = 1 
AND b.start_date BETWEEN '2025-07-02' AND '2025-07-04' AND b.end_date BETWEEN '2025-07-02' AND '2025-07-04';
-- ή αλλιώς
SELECT CASE WHEN COUNT(b.room_id) = 0 THEN 'Available' ELSE 'Not Available' END AS status 
FROM rooms r 
INNER JOIN hotels h ON r.hotel_id = h.id 
INNER JOIN cities c ON h.city_id = c.id 
INNER JOIN bookings b ON r.id = b.room_id
WHERE b.room_id = 1 
AND b.start_date BETWEEN '2025-07-02' AND '2025-07-04' AND b.end_date BETWEEN '2025-07-02' AND '2025-07-04';
-- THIRD QUESTION
CREATE INDEX idx_year_month_total_bookings ON monthly_booking_summary(`year_month`, total_bookings);

SELECT h.name AS hotel_name, c.name AS city_name, m.total_bookings, m.`year_month` 
FROM hotels h 
INNER JOIN cities c ON h.city_id = c.id 
INNER JOIN monthly_booking_summary m ON h.id = m.hotel_id
WHERE m.`year_month` = '2025-07' 
ORDER BY m.total_bookings DESC 
LIMIT 3;

DROP INDEX idx_year_month_total_bookings ON monthly_booking_summary;
-- FOURTH QUESTION
SELECT /*JSON_ARRAYAGG(*/JSON_OBJECT('booking_id', b.id, 'hotel_name', h.name, 'room_number', 
r.room_number, 'start_date', b.start_date, 'end_date', b.end_date)/*)*/ AS bookingsjson
FROM bookings b
INNER JOIN users u ON b.user_id = u.id
INNER JOIN rooms r ON b.room_id = r.id
INNER JOIN hotels h ON r.hotel_id = h.id
WHERE u.email = 'info@infoxoros.gr';
-- FIFTH QUESTION
EXPLAIN SELECT r.id, r.hotel_id, r.room_number, r.capacity, c.name, b.start_date, b.end_date 
FROM rooms r 
INNER JOIN hotels h ON r.hotel_id = h.id 
INNER JOIN cities c ON h.city_id = c.id 
LEFT JOIN bookings b ON r.id = b.room_id
WHERE c.name = 'Athens' 
AND NOT EXISTS (SELECT * FROM bookings b1 WHERE b1.room_id = r.id AND b1.start_date >= '2025-07-01' AND b1.end_date <= '2025-07-10');
-- ή αλλιώς
EXPLAIN SELECT r.id, r.hotel_id, r.room_number, r.capacity, c.name, b.start_date, b.end_date 
FROM rooms r 
INNER JOIN hotels h ON r.hotel_id = h.id 
INNER JOIN cities c ON h.city_id = c.id 
LEFT JOIN bookings b ON r.id = b.room_id
WHERE c.name = 'Athens' 
AND r.id NOT IN (SELECT room_id FROM bookings WHERE start_date >= '2025-07-01' AND end_date <= '2025-07-10');
-- SIXTH QUESTION
INSERT INTO users(full_name, email) 
VALUES ('Panagiotis Chronopoulos', 'panos_chron@hotmail.com');
COMMIT;

INSERT INTO rooms (hotel_id, room_number, capacity) 
VALUES (1, '103', 2);
COMMIT;

-- Η συγκεκριμένη procedure υπήρχε ήδη στο advanced_mysql_evaluation.sql αρχείο, γραμμές -> 96-128
CALL make_safe_booking(3, 4, CURRENT_DATE(), CURRENT_DATE() + 5);

SELECT * 
FROM bookings 
WHERE user_id = 3;
-- SEVENTH QUESTION
-- Η συγκεκριμένη trigger υπήρχε ήδη στο advanced_mysql_evaluation.sql αρχείο, γραμμές -> 57-65
SELECT * 
FROM booking_logs;
-- EIGHTH QUESTION
SELECT * 
FROM rooms;

UPDATE rooms 
SET deleted = TRUE 
WHERE id = 1;
COMMIT;

SELECT * 
FROM rooms;
-- NINTH QUESTION
CREATE OR REPLACE VIEW available_rooms_today AS
SELECT c.id AS city_id, c.name AS city_name, h.id AS hotel_id, h.name AS hotel_name, r.id AS room_id, r.room_number
FROM cities c 
INNER JOIN hotels h ON h.city_id = c.id
INNER JOIN rooms r ON r.hotel_id = h.id
INNER JOIN bookings b ON r.id = b.room_id 
AND CURRENT_DATE() NOT BETWEEN b.start_date AND b.end_date;

SELECT * 
FROM available_rooms_today;
-- TENTH QUESTION
-- Ποια indexes χρειάζονται για να βελτιστοποιηθεί το query διαθεσιμότητας;
-- Απάντηση: Δημιουργούμε indexes στις στήλες που χρησιμοποιούμε στα where clauses των queries για να βρούμε τα δεδομένα που επιθυμούμε 
-- πιο αποδοτικά. Όταν στα where clauses των queries χρησιμοποιούμε περισσότερες από 1 στήλες, καλό θα είναι να δημιουργούμε 
-- composite indexes δηλαδή indexes που περιέχουν περισσότερες από 1 στήλες. Όταν έχουμε στήλες με data type -> text θα πρέπει 
-- να δημιουργούμε fulltext indexes και στα where clauses χρησιμοποιούμε το MATCH() AGAINST("") για καλύτερη απόδοση. Έπισης όταν χρησιμοποιούμε 
-- joins στα queries μας οι στήλες που χρησιμοποιούνται στα joins θα πρέπει να έχουνε indexes 
-- (primary key indexes και στα ξένα κλειδιά αν χρειάζεται να φτιάξουμε indexes). Τέλος είναι σημαντικό κάθε table να έχει 
-- από ένα primary key ή συνθετικό primary key(αν χρειάζεται) επειδή κάθε primary key 
-- όταν δημιουργείται φτιάχνει και από 1 index που είναι σημαντικό για την αποδοτικότητα 
-- (φυσικά και οι στήλες που είναι unique φτιάχνουν και αυτές αυτόματα indexes).
-- Ποια στρατηγική JOIN είναι καλύτερη σε μεγάλα datasets;
-- Απάντηση: Ανάλογα με την κάθε περίπτωση η καλύτερη στρατηγική είναι η inner join ή η left join
-- (ή right join παίρνουμε το ίδιο αποτέλεσμα αν βάλουμε ανάποδα τους πίνακες).
DROP DATABASE IF EXISTS hotel_booking;