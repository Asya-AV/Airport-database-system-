CREATE SCHEMA airport;

CREATE TABLE airport.Plane (
    plane_id INTEGER PRIMARY KEY,
    model VARCHAR(50) NOT NULL,
    capacity INTEGER NOT NULL,
    issue_year INTEGER NOT NULL,
    last_maintenance DATE NOT NULL
);

CREATE TABLE airport.Flight (
    flight_id INTEGER PRIMARY KEY,
    departure TIMESTAMP NOT NULL,
    arrival TIMESTAMP NOT NULL,
    plane_id INTEGER NOT NULL,
    FOREIGN KEY (plane_id) REFERENCES airport.Plane(plane_id)
);

CREATE TABLE airport.Pilot (
    pilot_id INTEGER PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    hire_date DATE NOT NULL,
    salary INTEGER NOT NULL
);

CREATE TABLE airport.Flight_pilot (
    flight_id INTEGER NOT NULL,
    pilot_id INTEGER NOT NULL,
    PRIMARY KEY (flight_id, pilot_id),
    FOREIGN KEY (flight_id) REFERENCES airport.Flight(flight_id),
    FOREIGN KEY (pilot_id) REFERENCES airport.Pilot(pilot_id)
);

CREATE TABLE airport.Passenger (
    passenger_id INTEGER PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    passport_num VARCHAR(50) NOT NULL
);

CREATE TABLE airport.Ticket (
    ticket_id INTEGER PRIMARY KEY,
    passenger_id INTEGER NOT NULL,
    seat_num VARCHAR(5) NOT NULL,
    price INTEGER NOT NULL,
    FOREIGN KEY (passenger_id) REFERENCES airport.Passenger(passenger_id)
);

CREATE TABLE airport.Flight_ticket (
    flight_id INTEGER NOT NULL,
    ticket_id INTEGER NOT NULL,
    PRIMARY KEY (flight_id, ticket_id),
    FOREIGN KEY (flight_id) REFERENCES airport.Flight(flight_id),
    FOREIGN KEY (ticket_id) REFERENCES airport.Ticket(ticket_id)
);

CREATE TABLE airport.PilotSalaryHistory (
    pilot_id INTEGER NOT NULL,
    salary INTEGER NOT NULL,
    history_dttm TIMESTAMP NOT NULL,
    PRIMARY KEY (pilot_id, history_dttm),
    FOREIGN KEY (pilot_id) REFERENCES airport.Pilot(pilot_id)
);