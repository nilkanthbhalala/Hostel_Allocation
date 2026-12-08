USE hostel_db;

INSERT IGNORE INTO Departments (name, capacity) VALUES
    ('Estate',   10),
    ('Accounts', 10);

-- Estate employees => ADMIN role. Accounts employee => should be denied.
INSERT IGNORE INTO Employees (first_name, last_name, email, title, department_id) VALUES
    ('Nilkanth',   'Bhalala', 'nilkanthbhalala1@gmail.com', 'Estate',
        (SELECT department_id FROM Departments WHERE name = 'Estate')),
    ('Neel', 'Bhalala',   'nilkanthbhalala9999@gmail.com', 'Accountant',
        (SELECT department_id FROM Departments WHERE name = 'Accounts'));

-- Student #1 is your NORMAL USER test account (has a room allocated below).
INSERT INTO Students (roll_number, first_name, last_name, email) VALUES
    ('MT2026129', 'Pulin',  'Mori', 'nilkanth.resume@gmail.com'),
    ('MT2026063', 'Pratap',   'Odedara',  'student.two@example.com'),
    ('MT2026083', 'Rushi',  'Sinh',   'student.three@example.com'),
    ('MT2026005', 'Akshath',   'Patel',  'student.four@example.com'),
    ('MT2026009', 'Tirth',  'Patel',  'student.five@example.com'),
    ('MT2026050', 'Krish',  'Vaghashiya',  'student.six@example.com')
ON DUPLICATE KEY UPDATE
    roll_number = VALUES(roll_number),
    first_name = VALUES(first_name),
    last_name = VALUES(last_name),
    email = VALUES(email);

-- 5 allocated, 31 available.
-- Student #6 has no room allocated
INSERT IGNORE INTO Hostel (name, floor, room_number, student_id) VALUES
    ('Lilavati Hostel', 1, '101', (SELECT student_id FROM Students WHERE roll_number = 'MT2026129')),
    ('Lilavati Hostel', 1, '102', NULL),
    ('Lilavati Hostel', 1, '103', NULL),
    ('Lilavati Hostel', 1, '104', NULL),
    ('Lilavati Hostel', 2, '201', (SELECT student_id FROM Students WHERE roll_number = 'MT2026083')),
    ('Lilavati Hostel', 2, '202', NULL),
    ('Lilavati Hostel', 2, '203', NULL),
    ('Lilavati Hostel', 2, '204', NULL),
    ('Lilavati Hostel', 3, '301', NULL),
    ('Lilavati Hostel', 3, '302', NULL),
    ('Lilavati Hostel', 3, '303', NULL),
    ('Lilavati Hostel', 3, '304', NULL),
    ('Bhaskara Hostel', 1, '101', (SELECT student_id FROM Students WHERE roll_number = 'MT2026005')),
    ('Bhaskara Hostel', 1, '102', NULL),
    ('Bhaskara Hostel', 1, '103', NULL),
    ('Bhaskara Hostel', 1, '104', NULL),
    ('Bhaskara Hostel', 2, '201', NULL),
    ('Bhaskara Hostel', 2, '202', (SELECT student_id FROM Students WHERE roll_number = 'MT2026063')),
    ('Bhaskara Hostel', 2, '203', NULL),
    ('Bhaskara Hostel', 2, '204', NULL),
    ('Bhaskara Hostel', 3, '301', NULL),
    ('Bhaskara Hostel', 3, '302', NULL),
    ('Bhaskara Hostel', 3, '303', NULL),
    ('Bhaskara Hostel', 3, '304', NULL),
    ('CV Raman Hostel', 1, '101', (SELECT student_id FROM Students WHERE roll_number = 'MT2026009')),
    ('CV Raman Hostel', 1, '102', NULL),
    ('CV Raman Hostel', 1, '103', NULL),
    ('CV Raman Hostel', 1, '104', NULL),
    ('CV Raman Hostel', 2, '201', NULL),
    ('CV Raman Hostel', 2, '202', NULL),
    ('CV Raman Hostel', 2, '203', NULL),
    ('CV Raman Hostel', 2, '204', NULL),
    ('CV Raman Hostel', 3, '301', NULL),
    ('CV Raman Hostel', 3, '302', NULL),
    ('CV Raman Hostel', 3, '303', NULL),
    ('CV Raman Hostel', 3, '304', NULL);
