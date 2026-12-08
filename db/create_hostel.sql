
CREATE DATABASE IF NOT EXISTS hostel_db;
USE hostel_db;

CREATE TABLE IF NOT EXISTS Departments (
    department_id   BIGINT       NOT NULL AUTO_INCREMENT,
    name            VARCHAR(100) NOT NULL,
    capacity        INT          NOT NULL,
    PRIMARY KEY (department_id)
);

CREATE TABLE IF NOT EXISTS Employees (
    employee_id     BIGINT       NOT NULL AUTO_INCREMENT,
    first_name      VARCHAR(100) NOT NULL,
    last_name       VARCHAR(100),
    email           VARCHAR(255) NOT NULL,
    title           VARCHAR(100),
    photograph_path VARCHAR(500),
    department_id   BIGINT       NOT NULL,
    PRIMARY KEY (employee_id)
);

CREATE TABLE IF NOT EXISTS Students (
    student_id      BIGINT       NOT NULL AUTO_INCREMENT,
    roll_number     VARCHAR(20)  NOT NULL,
    first_name      VARCHAR(100) NOT NULL,
    last_name       VARCHAR(100),
    email           VARCHAR(255) NOT NULL,
    photograph_path VARCHAR(500),
    PRIMARY KEY (student_id)
);

-- One row = one room. Admin room creation inserts a row with student_id NULL,
-- making the new room immediately available for allocation.
CREATE TABLE IF NOT EXISTS Hostel (
    id              BIGINT       NOT NULL AUTO_INCREMENT,
    name            VARCHAR(100) NOT NULL,
    floor           INT          NOT NULL,
    room_number     VARCHAR(10)  NOT NULL,
    student_id      BIGINT       NULL,
    version         BIGINT       NOT NULL DEFAULT 0,   -- optimistic locking (@Version)
    PRIMARY KEY (id)
);
