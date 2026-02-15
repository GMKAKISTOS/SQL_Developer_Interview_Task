-- ΣΕΝΑΡΙΟ: Σύστημα Κρατήσεων Ξενοδοχείων
-- Ημερομηνία δημιουργίας: 2025-06-03 17:28:29
-- Περιγραφή: Δημιουργία βάσης δεδομένων, πινάκων και δεδομένων για αξιολόγηση δεξιοτήτων σε MySQL/MariaDB

-- DROP DATABASE IF EXISTS hotel_booking;
CREATE DATABASE IF NOT EXISTS hotel_booking CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE hotel_booking;

-- Πίνακας πόλεων
CREATE TABLE cities (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    country VARCHAR(100) NOT NULL
);

-- Πίνακας χρηστών
CREATE TABLE users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(255) NOT NULL,
    email VARCHAR(255) UNIQUE NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Πίνακας ξενοδοχείων
CREATE TABLE hotels (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    city_id INT NOT NULL,
    deleted BOOLEAN DEFAULT FALSE,
    FOREIGN KEY (city_id) REFERENCES cities(id)
);

-- Πίνακας δωματίων
CREATE TABLE rooms (
    id INT AUTO_INCREMENT PRIMARY KEY,
    hotel_id INT NOT NULL,
    room_number VARCHAR(10) NOT NULL,
    capacity INT DEFAULT 1,
    deleted BOOLEAN DEFAULT FALSE,
    FOREIGN KEY (hotel_id) REFERENCES hotels(id)
);

-- Πίνακας κρατήσεων
CREATE TABLE bookings (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    room_id INT NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id),
    FOREIGN KEY (room_id) REFERENCES rooms(id),
    CHECK (start_date < end_date)
);

-- Δείκτες για ταχύτερες αναζητήσεις
CREATE INDEX idx_city_name ON cities(name);
CREATE INDEX idx_hotel_city_id ON hotels(city_id);
CREATE INDEX idx_booking_dates ON bookings(room_id, start_date, end_date);

-- Εισαγωγή παραδειγματικών δεδομένων
INSERT INTO cities (name, country) VALUES ('Athens', 'Greece'), ('Rome', 'Italy');
COMMIT;

INSERT INTO users (full_name, email) VALUES 
('Nektarios Karvelas', 'info@infoxoros.gr'),
('Test User', 'user@example.com');
COMMIT;

INSERT INTO hotels (name, city_id) VALUES 
('Athens Grand Hotel', 1),
('Rome Palace Hotel', 2);
COMMIT;

INSERT INTO rooms (hotel_id, room_number, capacity) VALUES 
(1, '101', 2),
(1, '102', 1),
(2, '201', 3);
COMMIT;

INSERT INTO bookings (user_id, room_id, start_date, end_date) VALUES 
(1, 1, '2025-07-01', '2025-07-05'),
(2, 3, '2025-07-10', '2025-07-15');
COMMIT;
