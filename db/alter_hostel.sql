USE hostel_db;

DROP PROCEDURE IF EXISTS apply_hostel_constraints;
DELIMITER //

CREATE PROCEDURE apply_hostel_constraints()
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM INFORMATION_SCHEMA.TABLE_CONSTRAINTS
        WHERE CONSTRAINT_SCHEMA = DATABASE()
          AND TABLE_NAME = 'Departments'
          AND CONSTRAINT_NAME = 'uq_department_name'
    ) THEN
        ALTER TABLE Departments
            ADD CONSTRAINT uq_department_name UNIQUE (name);
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM INFORMATION_SCHEMA.TABLE_CONSTRAINTS
        WHERE CONSTRAINT_SCHEMA = DATABASE()
          AND TABLE_NAME = 'Departments'
          AND CONSTRAINT_NAME = 'chk_department_capacity'
    ) THEN
        ALTER TABLE Departments
            ADD CONSTRAINT chk_department_capacity CHECK (capacity > 0);
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM INFORMATION_SCHEMA.TABLE_CONSTRAINTS
        WHERE CONSTRAINT_SCHEMA = DATABASE()
          AND TABLE_NAME = 'Employees'
          AND CONSTRAINT_NAME = 'uq_employee_email'
    ) THEN
        ALTER TABLE Employees
            ADD CONSTRAINT uq_employee_email UNIQUE (email);
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM INFORMATION_SCHEMA.TABLE_CONSTRAINTS
        WHERE CONSTRAINT_SCHEMA = DATABASE()
          AND TABLE_NAME = 'Employees'
          AND CONSTRAINT_NAME = 'fk_employee_department'
    ) THEN
        ALTER TABLE Employees
            ADD CONSTRAINT fk_employee_department FOREIGN KEY (department_id)
                REFERENCES Departments (department_id);
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM INFORMATION_SCHEMA.TABLE_CONSTRAINTS
        WHERE CONSTRAINT_SCHEMA = DATABASE()
          AND TABLE_NAME = 'Students'
          AND CONSTRAINT_NAME = 'uq_student_roll_number'
    ) THEN
        ALTER TABLE Students
            ADD CONSTRAINT uq_student_roll_number UNIQUE (roll_number);
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM INFORMATION_SCHEMA.TABLE_CONSTRAINTS
        WHERE CONSTRAINT_SCHEMA = DATABASE()
          AND TABLE_NAME = 'Students'
          AND CONSTRAINT_NAME = 'uq_student_email'
    ) THEN
        ALTER TABLE Students
            ADD CONSTRAINT uq_student_email UNIQUE (email);
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM INFORMATION_SCHEMA.TABLE_CONSTRAINTS
        WHERE CONSTRAINT_SCHEMA = DATABASE()
          AND TABLE_NAME = 'Hostel'
          AND CONSTRAINT_NAME = 'uq_hostel_name_room'
    ) THEN
        ALTER TABLE Hostel
            ADD CONSTRAINT uq_hostel_name_room UNIQUE (name, room_number);
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM INFORMATION_SCHEMA.TABLE_CONSTRAINTS
        WHERE CONSTRAINT_SCHEMA = DATABASE()
          AND TABLE_NAME = 'Hostel'
          AND CONSTRAINT_NAME = 'uq_hostel_student'
    ) THEN
        ALTER TABLE Hostel
            ADD CONSTRAINT uq_hostel_student UNIQUE (student_id);
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM INFORMATION_SCHEMA.TABLE_CONSTRAINTS
        WHERE CONSTRAINT_SCHEMA = DATABASE()
          AND TABLE_NAME = 'Hostel'
          AND CONSTRAINT_NAME = 'chk_hostel_floor'
    ) THEN
        ALTER TABLE Hostel
            ADD CONSTRAINT chk_hostel_floor CHECK (floor >= 0);
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM INFORMATION_SCHEMA.TABLE_CONSTRAINTS
        WHERE CONSTRAINT_SCHEMA = DATABASE()
          AND TABLE_NAME = 'Hostel'
          AND CONSTRAINT_NAME = 'fk_hostel_student'
    ) THEN
        ALTER TABLE Hostel
            ADD CONSTRAINT fk_hostel_student FOREIGN KEY (student_id)
                REFERENCES Students (student_id) ON DELETE SET NULL;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM INFORMATION_SCHEMA.STATISTICS
        WHERE TABLE_SCHEMA = DATABASE()
          AND TABLE_NAME = 'Hostel'
          AND INDEX_NAME = 'idx_hostel_floor'
    ) THEN
        CREATE INDEX idx_hostel_floor ON Hostel (floor);
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM INFORMATION_SCHEMA.STATISTICS
        WHERE TABLE_SCHEMA = DATABASE()
          AND TABLE_NAME = 'Hostel'
          AND INDEX_NAME = 'idx_hostel_name'
    ) THEN
        CREATE INDEX idx_hostel_name ON Hostel (name);
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM INFORMATION_SCHEMA.STATISTICS
        WHERE TABLE_SCHEMA = DATABASE()
          AND TABLE_NAME = 'Employees'
          AND INDEX_NAME = 'idx_employee_department'
    ) THEN
        CREATE INDEX idx_employee_department ON Employees (department_id);
    END IF;
END//

CALL apply_hostel_constraints()//
DROP PROCEDURE apply_hostel_constraints//

DELIMITER ;
