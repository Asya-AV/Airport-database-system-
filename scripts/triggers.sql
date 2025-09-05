-- Логирование изменений зп пилотов
CREATE OR REPLACE FUNCTION airport.log_salary_change()
RETURNS TRIGGER
AS $$
BEGIN
    IF NEW.salary <> OLD.salary THEN
        INSERT INTO airport.PilotSalaryHistory (pilot_id, salary, history_dttm)
        VALUES (NEW.pilot_id, NEW.salary, CURRENT_TIMESTAMP);
    END IF;
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_log_salary_change
AFTER UPDATE ON airport.Pilot
FOR EACH ROW
WHEN (OLD.salary IS DISTINCT FROM NEW.salary)
EXECUTE FUNCTION airport.log_salary_change();



-- Проверка вместимости самолета при продаже билета
CREATE OR REPLACE FUNCTION airport.check_plane_capacity()
RETURNS TRIGGER
AS $$
DECLARE
    c_capacity INTEGER;
    c_sold_tickets INTEGER;
BEGIN
    SELECT p.capacity INTO c_capacity
    FROM airport.Plane p
    JOIN airport.Flight f ON p.plane_id = f.plane_id
    JOIN airport.Flight_ticket ft ON f.flight_id = ft.flight_id
    WHERE ft.ticket_id = NEW.ticket_id;
    
    SELECT COUNT(*) INTO c_sold_tickets
    FROM airport.Flight_ticket ft
    JOIN airport.Flight f ON ft.flight_id = f.flight_id
    WHERE f.flight_id = (
        SELECT flight_id FROM airport.Flight_ticket WHERE ticket_id = NEW.ticket_id
    );
    
    IF c_sold_tickets > c_capacity THEN
        RAISE EXCEPTION 'Невозможно продать билет. Самолет уже заполнен';
    END IF;
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_check_capacity_before_insert
BEFORE INSERT ON airport.Flight_ticket
FOR EACH ROW
EXECUTE FUNCTION airport.check_plane_capacity();



-- Проверка достаточного времени отдыха пилота между рейсами  
CREATE OR REPLACE FUNCTION airport.check_pilot_schedule()
RETURNS TRIGGER
AS $$
DECLARE
    prev_flight_end TIMESTAMP;
    min_interval INTERVAL := INTERVAL '8 hours';
BEGIN
    SELECT f.arrival INTO prev_flight_end
    FROM airport.Flight f
    JOIN airport.Flight_pilot fp ON f.flight_id = fp.flight_id
    WHERE fp.pilot_id = NEW.pilot_id
    AND f.arrival < (SELECT departure FROM airport.Flight WHERE flight_id = NEW.flight_id)
    ORDER BY f.arrival DESC
    LIMIT 1;
    

    IF prev_flight_end IS NOT NULL AND 
       (SELECT departure FROM airport.Flight WHERE flight_id = NEW.flight_id) < prev_flight_end + min_interval THEN
        RAISE EXCEPTION 
            'Пилот % должен иметь минимум % отдыха между рейсами. Предыдущий рейс закончился %',
            NEW.pilot_id, min_interval, prev_flight_end;
    END IF;
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_check_pilot_schedule
BEFORE INSERT OR UPDATE ON airport.Flight_pilot
FOR EACH ROW
EXECUTE FUNCTION airport.check_pilot_schedule();