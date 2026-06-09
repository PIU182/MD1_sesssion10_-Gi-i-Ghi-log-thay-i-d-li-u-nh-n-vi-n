CREATE TABLE employees (
    emp_id SERIAL PRIMARY KEY ,
    emp_name VARCHAR(100) NOT NULL ,
    emp_position VARCHAR(50) NOT NULL ,
    emp_salary NUMERIC(10, 2) NOT NULL
);

CREATE TABLE employees_log (
    log_id SERIAL PRIMARY KEY ,
    employee_id INT NOT NULL ,
    operation VARCHAR(50) NOT NULL ,
    old_data JSONB ,
    new_data JSONB ,
    change_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
-- Vier function them vao log
CREATE OR REPLACE FUNCTION insert_employee_log()
RETURNS TRIGGER AS $$
BEGIN
    IF TG_OP = 'INSERT' THEN
        INSERT INTO employees_log(employee_id, operation, old_data, new_data, change_time) VALUES
        (NEW.emp_id, TG_OP, NULL, to_jsonb(NEW), CURRENT_TIMESTAMP);
        RETURN NEW;
    ELSIF TG_OP = 'UPDATE' THEN
        INSERT INTO employees_log(employee_id, operation, old_data, new_data, change_time) VALUES
            (NEW.emp_id, TG_OP, to_jsonb(OLD), to_jsonb(NEW), CURRENT_TIMESTAMP);
        RETURN NEW;
    ELSIF TG_OP = 'DELETE' THEN
        INSERT INTO employees_log(employee_id, operation, old_data, new_data, change_time) VALUES
            (OLD.emp_id, TG_OP, to_jsonb(OLD), NULL, CURRENT_TIMESTAMP);
        RETURN OLD;
    end if;
end;
$$ LANGUAGE plpgsql;

--Viet trigger them vao log
CREATE OR REPLACE TRIGGER trg_insert_employee_log
AFTER INSERT OR UPDATE OR DELETE ON employees
FOR EACH ROW
EXECUTE FUNCTION insert_employee_log();

--Them nhan vien
INSERT INTO employees (emp_name, emp_position, emp_salary)
VALUES ('Nguyen Van A', 'Developer', 15000000);

INSERT INTO employees (emp_name, emp_position, emp_salary)
VALUES ('Tran Thi B', 'Tester', 12000000);

--Sua thong tin nhan vien
UPDATE employees
SET emp_salary = 18000000,
    emp_position = 'Senior Developer'
WHERE emp_id = 1;

-- Xóa nhân viên
DELETE FROM employees
WHERE emp_id = 2;

SELECT * FROM employees;
SELECT * FROM employees_log