CREATE DATABASE StudentManagement;

USE StudentManagement;

CREATE TABLE students (
    student_id VARCHAR(5) PRIMARY KEY,
    full_name VARCHAR(50) NOT NULL,
    total_debt DECIMAL(10, 2) DEFAULT 0
);

CREATE TABLE subjects (
    subject_id VARCHAR(5) PRIMARY KEY,
    subject_name VARCHAR(50) NOT NULL,
    credits INT CHECK (credits > 0)
);

CREATE TABLE grades (
    student_id VARCHAR(5),
    subject_id VARCHAR(5),
    score DECIMAL(4, 2) CHECK (score BETWEEN 0 AND 10),
    PRIMARY KEY (student_id, subject_id),
    FOREIGN KEY (student_id) REFERENCES students (student_id),
    FOREIGN KEY (subject_id) REFERENCES subjects (subject_id)
);

CREATE TABLE grade_log (
    log_id INT PRIMARY KEY AUTO_INCREMENT,
    student_id VARCHAR(5),
    old_score DECIMAL(4, 2),
    new_score DECIMAL(4, 2),
    change_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (student_id) REFERENCES students (student_id)
);

INSERT INTO
    students (
        student_id,
        full_name,
        total_debt
    )
VALUES (
        'SV01',
        'Nguyen Van An',
        2500000
    ),
    ('SV03', 'Le Hoang Nam', 0),
    (
        'SV04',
        'Pham Thu Ha',
        3500000
    ),
    (
        'SV05',
        'Do Minh Quan',
        500000
    );

INSERT INTO
    subjects (
        subject_id,
        subject_name,
        credits
    )
VALUES ('SUB01', 'Database', 3),
    (
        'SUB02',
        'Java Programming',
        4
    ),
    ('SUB03', 'Web Development', 3),
    ('SUB04', 'Data Structures', 4),
    (
        'SUB05',
        'Operating Systems',
        3
    );

INSERT INTO
    grades (student_id, subject_id, score)
VALUES ('SV01', 'SUB01', 8.5),
    ('SV01', 'SUB02', 7.0),
    ('SV01', 'SUB03', 9.0),
    ('SV03', 'SUB02', 8.0),
    ('SV03', 'SUB05', 9.5),
    ('SV04', 'SUB03', 5.5),
    ('SV04', 'SUB04', 6.0),
    ('SV05', 'SUB01', 7.8),
    ('SV05', 'SUB05', 8.2);

INSERT INTO
    grade_log (
        student_id,
        old_score,
        new_score
    )
VALUES ('SV01', 7.5, 8.5),
    ('SV03', 5.0, 6.5),
    ('SV04', 4.5, 5.5);

-- cau 1
DELIMITER / /

CREATE TRIGGER tg_check_score
BEFORE INSERT
ON grades
FOR EACH ROW
BEGIN
    IF NEW.score < 0 THEN
        SET NEW.score = 0;
    ELSEIF NEW.score > 10 THEN
        SET NEW.score = 10;
    END IF;
END //

DELIMITER;

-- cau 2
START TRANSACTION;

INSERT INTO
    students (student_id, full_name)
VALUES ('SV02', 'Ha Bich Ngoc');

UPDATE students SET total_debt = 5000000 WHERE student_id = 'SV02';

COMMIT;

-- cau 3
DELIMITER / /

CREATE TRIGGER tg_log_grade_update
AFTER UPDATE
ON grades
FOR EACH ROW
BEGIN
    IF NEW.score <> OLD.score THEN
        INSERT INTO grade_log(student_id, old_score, new_score, change_date)
        VALUES (NEW.student_id, OLD.score, NEW.score, NOW());
    END IF;
END //

DELIMITER;

-- cau 4
DELIMITER / /

CREATE PROCEDURE sp_pay_tuition()
BEGIN
    DECLARE current_debt DECIMAL(10,2);

    START TRANSACTION;

    UPDATE students
    SET total_debt = total_debt - 2000000
    WHERE student_id = 'SV01';

    SELECT total_debt INTO current_debt
    FROM students
    WHERE student_id = 'SV01';
 
    IF current_debt < 0 THEN
        ROLLBACK;
    ELSE
        COMMIT;
    END IF;
END //

DELIMITER;

-- cau 5
DELIMITER / /

CREATE TRIGGER tg_prevent_pass_update
BEFORE UPDATE
ON grades
FOR EACH ROW 
BEGIN
    IF OLD.score >= 4.0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Sinh viên không được phép sửa điểm';
    END IF;
END //

DELIMITER;