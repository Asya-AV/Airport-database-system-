-- Представление для анализа информации о доходности рейсов 
CREATE VIEW airport.flight_passenger_stats AS
SELECT 
    f.flight_id,
    f.departure,
    f.arrival,
    p.model AS plane_model,
    SUM(t.price) AS total_revenue
FROM airport.Flight f
JOIN airport.Plane p ON f.plane_id = p.plane_id
LEFT JOIN airport.Flight_ticket ft ON f.flight_id = ft.flight_id
LEFT JOIN  airport.Ticket t ON ft.ticket_id = t.ticket_id
GROUP BY f.flight_id, f.departure, f.arrival, p.model;

-- Представление для анализа информации о пилотах
CREATE VIEW airport.pilot_flight_info AS
SELECT 
    pl.pilot_id,
    pl.first_name,
    pl.last_name,
    pl.hire_date,
    pl.salary,
    COUNT(DISTINCT fp.flight_id) AS total_flights,
    MIN(f.departure) AS first_flight,
    MAX(f.departure) AS last_flight
FROM airport.Pilot pl
LEFT JOIN airport.Flight_pilot fp ON pl.pilot_id = fp.pilot_id
LEFT JOIN airport.Flight f ON fp.flight_id = f.flight_id
GROUP BY pl.pilot_id, pl.first_name, pl.last_name, pl.hire_date, pl.salary;