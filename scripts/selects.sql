/* Получить данные конкретного пассажира с ID 1 */
SELECT * FROM airport.Passenger WHERE passenger_id = 1;

/* Получить первых 5 пассажиров */
SELECT * FROM airport.Passenger ORDER BY passenger_id LIMIT 5;

/* Получить второй набор из 5 пассажиров */
SELECT * FROM airport.Passenger ORDER BY passenger_id OFFSET 5 LIMIT 5;

/* Получить общее количество рейсов для каждой модели самолета */
SELECT 
    p.model,
    COUNT(f.flight_id) AS flight_count
FROM airport.Plane p
LEFT JOIN airport.Flight f ON p.plane_id = f.plane_id
GROUP BY p.model
ORDER BY flight_count DESC;

/* Получить детали рейсов с пилотами и моделей самолета*/
SELECT 
    f.flight_id,
    p.first_name || ' ' || p.last_name AS pilot_name,
    f.departure,
    f.arrival,
    pl.model AS plane_model
FROM airport.Flight f
JOIN airport.Flight_pilot fp ON f.flight_id = fp.flight_id
JOIN airport.Pilot p ON fp.pilot_id = p.pilot_id
JOIN airport.Plane pl ON f.plane_id = pl.plane_id;

/* Получить среднюю цену билетов для рейсов с более чем 0 билетами */
SELECT 
    f.flight_id,
    AVG(t.price) AS avg_price
FROM airport.Flight f
JOIN airport.Flight_ticket ft ON f.flight_id = ft.flight_id
JOIN airport.Ticket t ON ft.ticket_id = t.ticket_id
GROUP BY f.flight_id
ORDER BY avg_price;

/* Получить топ-5 пассажиров, купивших самые дорогие билеты */
SELECT 
    p.passenger_id,
    p.first_name,
    p.last_name,
    MAX(t.price) AS max_ticket_price
FROM airport.Passenger p
JOIN airport.Ticket t ON p.passenger_id = t.passenger_id
GROUP BY p.passenger_id, p.first_name, p.last_name
ORDER BY max_ticket_price DESC
LIMIT 5;

/* Получить уникальные модели самолетов */
SELECT DISTINCT model FROM airport.Plane;

/* Классифицировать пассажиров по цене купленных билетов */
SELECT 
    p.passenger_id,
    p.first_name || ' ' || p.last_name AS passenger_name,
    MAX(t.price) AS max_ticket_price,
    CASE
        WHEN MAX(t.price) > 10000 THEN 'VIP (очень богатый)'
        WHEN MAX(t.price) BETWEEN 8000 AND 10000 THEN 'Премиум (богатый)'
        WHEN MAX(t.price) BETWEEN 5000 AND 7999 THEN 'Стандарт (средний класс)'
        ELSE 'Эконом (бюджетный)'
    END AS passenger_category
FROM airport.Passenger p
JOIN airport.Ticket t ON p.passenger_id = t.passenger_id
GROUP BY p.passenger_id, p.first_name, p.last_name
ORDER BY max_ticket_price DESC;

/* Получить среднюю зарплату пилотов по годам найма */
SELECT 
    EXTRACT(YEAR FROM hire_date) AS hire_year,
    AVG(salary) AS avg_salary
FROM airport.Pilot
GROUP BY EXTRACT(YEAR FROM hire_date)
ORDER BY hire_year;

/* Найти самолеты, требующие техобслуживания */
SELECT 
    plane_id,
    model,
    last_maintenance,
    CURRENT_DATE - last_maintenance AS days_since_maintenance
FROM airport.Plane
WHERE CURRENT_DATE - last_maintenance > 90
ORDER BY days_since_maintenance DESC;

/* Актуальная зарплата пилота (из основной таблицы) */
SELECT salary FROM airport.Pilot WHERE pilot_id = 4;

/* Получить историю изменения зарплат для пилота с ID 4 */
SELECT 
    pilot_id,
    salary,
    history_dttm
FROM airport.PilotSalaryHistory
WHERE pilot_id = 4
ORDER BY history_dttm DESC;