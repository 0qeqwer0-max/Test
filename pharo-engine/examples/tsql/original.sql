create database tatabase;

use tatabase;

create table students(
student_id int primary key,
first_name varchar(60),
last_name varchar(60),
FullName AS (first_name + ' ' + last_name),
date_of_birth date
);

create table instructors(
instructor_id int primary key,
first_name varchar(60),
last_name varchar(60),
FullName AS (first_name + ' ' + last_name),
);

create table department(
dep_id int primary key,
instructor_id int foreign key references instructors(instructor_id)
);

create table course(
c_id int primary key,
Title NVARCHAR(150) NOT NULL,
CreditHours INT NOT NULL
);

create table result(
result_id int primary key,
grad nvarchar(10)
);


create table enrollment(
c_id int foreign key references course(c_id),
student_id int foreign key references students(student_id),
primary key (c_id, student_id)
);




-- 1. Insert Students (FullName is computed automatically)
INSERT INTO students (student_id, first_name, last_name, date_of_birth)
VALUES 
    (1, 'Alice', 'Johnson', '2003-05-14'),
    (2, 'Bob', 'Smith', '2002-11-23'),
    (3, 'Charlie', 'Brown', '2004-02-08'),
    (4, 'Diana', 'Prince', '2003-08-30'),
    (5, 'Ethan', 'Hunt', '2001-12-19');

-- 2. Insert Instructors (FullName is computed automatically)
INSERT INTO instructors (instructor_id, first_name, last_name)
VALUES 
    (101, 'Alan', 'Turing'),
    (102, 'Grace', 'Hopper'),
    (103, 'Ada', 'Lovelace'),
    (104, 'Linus', 'Torvalds');

-- 3. Insert Departments (References instructors)
INSERT INTO department (dep_id, instructor_id)
VALUES 
    (10, 101),
    (20, 102),
    (30, 103);

-- 4. Insert Courses
INSERT INTO course (c_id, Title, CreditHours)
VALUES 
    (501, N'Introduction to Computer Science', 3),
    (502, N'Database Management Systems', 4),
    (503, N'Algorithms and Data Structures', 4),
    (504, N'Operating Systems', 3);

-- 5. Insert Results (Grade lookup table)
INSERT INTO result (result_id, grad)
VALUES 
    (1, N'A'),
    (2, N'A-'),
    (3, N'B+'),
    (4, N'B'),
    (5, N'C'),
    (6, N'F'),
    (7, N'In Progress');

-- 6. Insert Enrollments (References course, students, and result)
INSERT INTO enrollment (c_id, student_id, result_id)
VALUES 
    (501, 1, 1), -- Alice took Intro to CS, got A
    (502, 1, 2), -- Alice took DBMS, got A-
    (501, 2, 3), -- Bob took Intro to CS, got B+
    (503, 2, 7), -- Bob is taking Algorithms (In Progress)
    (502, 3, 1), -- Charlie took DBMS, got A
    (504, 3, 4), -- Charlie took OS, got B
    (501, 4, 5), -- Diana took Intro to CS, got C
    (503, 4, 6), -- Diana took Algorithms, got F
    (504, 5, 7); -- Ethan is taking OS (In Progress)



    SELECT 
    s.student_id,
    s.FullName AS StudentName,
    c.Title AS CourseTitle,
    c.CreditHours,
    r.grad AS Grade
FROM enrollment e
JOIN students s ON e.student_id = s.student_id
JOIN course c ON e.c_id = c.c_id
JOIN result r ON e.result_id = r.result_id
ORDER BY s.student_id, c.c_id;
