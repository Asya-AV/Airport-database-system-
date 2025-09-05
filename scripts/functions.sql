-- Добавление нового рейса
CREATE OR REPLACE PROCEDURE airport.add_flight(c_flight_id INTEGER, c_departure TIMESTAMP, c_arrival TIMESTAMP, c_plane_id INTEGER)
AS $$ 
BEGIN
	IF EXISTS (SELECT 1 FROM airport.Flight WHERE flight_id = c_flight_id) THEN
        RAISE EXCEPTION 'Рейс с ID % уже существует', c_flight_id;
    END IF;

    IF NOT EXISTS (SELECT 1 FROM airport.Plane WHERE plane_id = c_plane_id) THEN
        RAISE EXCEPTION 'Самолет с ID % не существует', c_plane_id;
    END IF;
    
    INSERT INTO airport.Flight (flight_id, departure, arrival, plane_id)
    VALUES (c_flight_id, c_departure, c_arrival, c_plane_id);
    
    COMMIT;
    RAISE NOTICE 'Рейс % успешно добавлен', c_flight_id;
END;
$$ LANGUAGE plpgsql;

CALL airport.add_flight(18, '2023-05-03 10:00:00', '2023-05-03 13:30:00', 5);


-- Расчет средней стоимости билетов на рейс
CREATE OR REPLACE FUNCTION airport.avg_ticket_price(c_flight_id INTEGER)
RETURNS DECIMAL(10,2)
AS $$
DECLARE
    v_avg_price DECIMAL(10,2);
BEGIN
    SELECT AVG(t.price) INTO v_avg_price
    FROM airport.Ticket t
    JOIN airport.Flight_ticket ft ON t.ticket_id = ft.ticket_id
    WHERE ft.flight_id = c_flight_id;
    
    IF v_avg_price IS NULL THEN
        RAISE NOTICE 'На рейс % нет проданных билетов', c_flight_id;
        RETURN 0;
    END IF;
    
    RETURN v_avg_price;
END;
$$ LANGUAGE plpgsql;

SELECT airport.avg_ticket_price(1) AS average_ticket_price;


-- Вывод самолетов в хронологическом порядке даты ТО
CREATE OR REPLACE FUNCTION airport.get_planes_by_maintenance_date()
RETURNS TABLE (plane_id INTEGER, model VARCHAR(50), last_maintenance DATE, days_since_maintenance INTEGER, maintenance_status TEXT) 
AS $$
BEGIN
    RETURN QUERY
    SELECT 
        p.plane_id,
        p.model,
        p.last_maintenance,
        (CURRENT_DATE - p.last_maintenance)::INTEGER AS days_since_maintenance,
		 CASE 
            WHEN (CURRENT_DATE - p.last_maintenance) > 830 THEN 'СРОЧНОЕ ТО требуется'
            WHEN (CURRENT_DATE - p.last_maintenance) > 750 THEN 'ТО рекомендуется'
            ELSE 'не требуется ТО'
        END AS maintenance_status
    FROM 
        airport.Plane p
    ORDER BY 
        p.last_maintenance;
END;
$$ LANGUAGE plpgsql;

SELECT * FROM airport.get_planes_by_maintenance_date();