-- ======================================================================
--  VEHICLE SERVICE BOOKING SYSTEM  -  MySQL database script
--  Run this file once:   mysql -u root -p < database.sql
--  (or open it in MySQL Workbench and press the lightning-bolt button)
-- ======================================================================

-- make the script safe for any client character set (emoji icons need utf8mb4)
SET NAMES utf8mb4;

DROP DATABASE IF EXISTS vehicle_service_booking;
CREATE DATABASE vehicle_service_booking CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE vehicle_service_booking;

-- ----------------------------------------------------------------------
-- 1. users : registered customers
-- ----------------------------------------------------------------------
CREATE TABLE users (
    user_id        INT AUTO_INCREMENT PRIMARY KEY,
    full_name      VARCHAR(100) NOT NULL,
    email          VARCHAR(100) NOT NULL UNIQUE,
    phone          VARCHAR(15)  NOT NULL,
    address        VARCHAR(255) NULL,
    password_hash  VARCHAR(255) NOT NULL,
    created_at     TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------
-- 2. admin : administrator accounts
-- ----------------------------------------------------------------------
CREATE TABLE admin (
    admin_id       INT AUTO_INCREMENT PRIMARY KEY,
    username       VARCHAR(30)  NOT NULL UNIQUE,
    full_name      VARCHAR(100) NOT NULL,
    password_hash  VARCHAR(255) NOT NULL
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------
-- 3. vehicles : vehicles owned by customers (one customer -> many vehicles)
-- ----------------------------------------------------------------------
CREATE TABLE vehicles (
    vehicle_id        INT AUTO_INCREMENT PRIMARY KEY,
    user_id           INT         NOT NULL,
    reg_number        VARCHAR(12) NOT NULL UNIQUE,
    vehicle_type      ENUM('Car','Bike','Scooter') NOT NULL,
    brand             VARCHAR(50) NOT NULL,
    model             VARCHAR(50) NOT NULL,
    manufacture_year  INT         NULL,
    created_at        TIMESTAMP   NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_vehicle_user FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------
-- 4. services : services offered by the workshop
-- ----------------------------------------------------------------------
CREATE TABLE services (
    service_id    INT AUTO_INCREMENT PRIMARY KEY,
    service_name  VARCHAR(100)  NOT NULL UNIQUE,
    description   VARCHAR(500)  NOT NULL,
    price         DECIMAL(10,2) NOT NULL CHECK (price >= 0),
    icon          VARCHAR(10)   NOT NULL DEFAULT '🔧',
    is_active     TINYINT(1)    NOT NULL DEFAULT 1
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------
-- 5a. time_slots : appointment time slots managed by the admin
-- ----------------------------------------------------------------------
CREATE TABLE time_slots (
    slot_id       INT AUTO_INCREMENT PRIMARY KEY,
    slot_label    VARCHAR(40) NOT NULL UNIQUE,
    max_bookings  INT         NOT NULL DEFAULT 3 CHECK (max_bookings > 0),
    is_active     TINYINT(1)  NOT NULL DEFAULT 1
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------
-- 5b. blocked_dates : days on which the workshop is closed
-- ----------------------------------------------------------------------
CREATE TABLE blocked_dates (
    blocked_id    INT AUTO_INCREMENT PRIMARY KEY,
    blocked_date  DATE         NOT NULL UNIQUE,
    reason        VARCHAR(100) NOT NULL
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------
-- 5. bookings : service bookings (customer + vehicle + service + date + slot)
-- ----------------------------------------------------------------------
CREATE TABLE bookings (
    booking_id      INT AUTO_INCREMENT PRIMARY KEY,
    user_id         INT           NOT NULL,
    vehicle_id      INT           NOT NULL,
    service_id      INT           NOT NULL,
    slot_id         INT           NOT NULL,
    booking_date    DATE          NOT NULL,
    comments        VARCHAR(500)  NULL,
    estimated_cost  DECIMAL(10,2) NOT NULL,
    final_cost      DECIMAL(10,2) NULL,
    status          ENUM('Pending','Confirmed','In Progress','Completed','Cancelled') NOT NULL DEFAULT 'Pending',
    admin_remarks   VARCHAR(255)  NULL,
    created_at      TIMESTAMP     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    completed_at    TIMESTAMP     NULL,
    CONSTRAINT fk_booking_user    FOREIGN KEY (user_id)    REFERENCES users(user_id)       ON DELETE CASCADE,
    CONSTRAINT fk_booking_vehicle FOREIGN KEY (vehicle_id) REFERENCES vehicles(vehicle_id),
    CONSTRAINT fk_booking_service FOREIGN KEY (service_id) REFERENCES services(service_id),
    CONSTRAINT fk_booking_slot    FOREIGN KEY (slot_id)    REFERENCES time_slots(slot_id)
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------
-- 6. feedback : rating and comment for a completed booking (one per booking)
-- ----------------------------------------------------------------------
CREATE TABLE feedback (
    feedback_id  INT AUTO_INCREMENT PRIMARY KEY,
    booking_id   INT          NOT NULL UNIQUE,
    user_id      INT          NOT NULL,
    rating       INT          NOT NULL CHECK (rating BETWEEN 1 AND 5),
    comments     VARCHAR(500) NULL,
    created_at   TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_feedback_booking FOREIGN KEY (booking_id) REFERENCES bookings(booking_id) ON DELETE CASCADE,
    CONSTRAINT fk_feedback_user    FOREIGN KEY (user_id)    REFERENCES users(user_id)       ON DELETE CASCADE
) ENGINE=InnoDB;

-- ======================================================================
--  SAMPLE DATA
--  Admin login    : username  admin            password  Admin@123
--  Customer login : email     rahul@example.com  password  Customer@123
--  Customer login : email     priya@example.com  password  Customer@123
--  (passwords are stored as PBKDF2 hashes, never as plain text)
-- ======================================================================

INSERT INTO admin (username, full_name, password_hash) VALUES
('admin', 'Workshop Administrator', 'pbkdf2$65536$tjYLOoH4SXGZNx/WpuvD3g==$gpjoLh+tPAV9TxHmst7Pxm/eaWCGc0IGR3/qqF+gOuA=');

INSERT INTO users (full_name, email, phone, address, password_hash) VALUES
('Rahul Sharma', 'rahul@example.com', '9876543210', '12, MG Road, Bengaluru, Karnataka', 'pbkdf2$65536$s7Nz+ydb5qPVMKMpbE90Kg==$Dy8hTKs77VkU+G0D1d5KgR8qmnnrcq9ktR360d5UWW8='),
('Priya Nair',   'priya@example.com', '9123456780', '45, Lake View Layout, Mysuru, Karnataka', 'pbkdf2$65536$s7Nz+ydb5qPVMKMpbE90Kg==$Dy8hTKs77VkU+G0D1d5KgR8qmnnrcq9ktR360d5UWW8='),
('Arjun Mehta',  'arjun@example.com', '9988776655', '7, Station Road, Mangaluru, Karnataka', 'pbkdf2$65536$s7Nz+ydb5qPVMKMpbE90Kg==$Dy8hTKs77VkU+G0D1d5KgR8qmnnrcq9ktR360d5UWW8=');

INSERT INTO vehicles (user_id, reg_number, vehicle_type, brand, model, manufacture_year) VALUES
(1, 'KA01AB1234', 'Car',     'Honda',   'City',       2019),
(1, 'KA03MN4521', 'Bike',    'Yamaha',  'R15',        2021),
(2, 'KA09CD7788', 'Scooter', 'Honda',   'Activa 6G',  2022),
(2, 'KA05EF3300', 'Car',     'Hyundai', 'i20',        2018),
(3, 'KA19GH9021', 'Bike',    'Royal Enfield', 'Classic 350', 2020);

INSERT INTO services (service_name, description, price, icon) VALUES
('General Service',       'Complete check-up with oil top-up, filter cleaning, chain/belt check and fluid levels.', 1500.00, '🔧'),
('Engine Oil Change',     'Old engine oil is drained and replaced with fresh oil and a new oil filter.',             800.00, '🛢️'),
('Brake Service',         'Brake pads, discs/drums and brake fluid are inspected, cleaned and adjusted.',           1200.00, '🛑'),
('Battery Replacement',   'Battery health test and replacement with a new battery including fitting.',              4500.00, '🔋'),
('Tyre Service',          'Wheel balancing, alignment, puncture repair and tyre rotation.',                          600.00, '🛞'),
('Washing and Cleaning',  'Exterior wash, interior vacuum cleaning, polishing and dashboard shine.',                 400.00, '🚿'),
('Engine Repair',         'Diagnosis and repair of engine problems such as noise, smoke or loss of power.',         5000.00, '⚙️'),
('Full Vehicle Inspection','150-point inspection of engine, brakes, suspension, electricals and body.',              999.00, '🔍');

INSERT INTO time_slots (slot_label, max_bookings) VALUES
('09:00 AM - 11:00 AM', 3),
('11:00 AM - 01:00 PM', 3),
('02:00 PM - 04:00 PM', 3),
('04:00 PM - 06:00 PM', 3);

INSERT INTO blocked_dates (blocked_date, reason) VALUES
(DATE_ADD(CURDATE(), INTERVAL 20 DAY), 'Workshop annual maintenance');

-- bookings: a mix of all five statuses (dates are relative to today so the demo never goes stale)
INSERT INTO bookings (user_id, vehicle_id, service_id, slot_id, booking_date, comments, estimated_cost, final_cost, status, admin_remarks, created_at, completed_at) VALUES
(1, 1, 1, 1, DATE_SUB(CURDATE(), INTERVAL 60 DAY), 'Regular 10,000 km service.',            1500.00, 1500.00, 'Completed', 'Service completed. Next service due in 6 months.', DATE_SUB(NOW(), INTERVAL 65 DAY), DATE_SUB(NOW(), INTERVAL 60 DAY)),
(1, 2, 2, 2, DATE_SUB(CURDATE(), INTERVAL 30 DAY), 'Engine sounds rough.',                    800.00,  850.00, 'Completed', 'Premium oil used, small extra charge.',            DATE_SUB(NOW(), INTERVAL 33 DAY), DATE_SUB(NOW(), INTERVAL 30 DAY)),
(1, 1, 3, 3, DATE_SUB(CURDATE(), INTERVAL 10 DAY), 'Brake pedal feels soft.',                1200.00, 1200.00, 'Completed', 'Brake pads cleaned and fluid replaced.',          DATE_SUB(NOW(), INTERVAL 12 DAY), DATE_SUB(NOW(), INTERVAL 10 DAY)),
(1, 1, 6, 1, DATE_ADD(CURDATE(), INTERVAL 3 DAY),  'Please clean the seats too.',             400.00, NULL,   'Pending',   NULL,                                              DATE_SUB(NOW(), INTERVAL 2 HOUR), NULL),
(2, 3, 5, 2, DATE_ADD(CURDATE(), INTERVAL 2 DAY),  'Rear tyre loses air.',                    600.00, NULL,   'Confirmed', 'Please arrive 10 minutes early.',                 DATE_SUB(NOW(), INTERVAL 1 DAY), NULL),
(2, 4, 8, 3, CURDATE(),                            'Before a long trip.',                     999.00, NULL,   'In Progress','Inspection started.',                            DATE_SUB(NOW(), INTERVAL 3 DAY), NULL),
(2, 4, 4, 4, DATE_ADD(CURDATE(), INTERVAL 5 DAY),  'Battery drains overnight.',              4500.00, NULL,   'Pending',   NULL,                                              DATE_SUB(NOW(), INTERVAL 1 HOUR), NULL),
(3, 5, 7, 1, DATE_SUB(CURDATE(), INTERVAL 5 DAY),  'Customer cancelled: travelling.',        5000.00, NULL,   'Cancelled', NULL,                                              DATE_SUB(NOW(), INTERVAL 9 DAY), NULL),
(3, 5, 1, 2, DATE_ADD(CURDATE(), INTERVAL 6 DAY),  'First service after purchase.',          1500.00, NULL,   'Pending',   NULL,                                              DATE_SUB(NOW(), INTERVAL 30 MINUTE), NULL);

INSERT INTO feedback (booking_id, user_id, rating, comments) VALUES
(1, 1, 5, 'Very professional team. Car runs smoothly after the service.'),
(2, 1, 4, 'Good work and on time. Slightly extra charge but worth it.');
