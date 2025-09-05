-- Индекс для ускорения поиска информации по ЗП пилота в определенное время
CREATE INDEX idx_pilot_salary_history ON airport.PilotSalaryHistory(pilot_id, history_dttm);

-- Индекс для ускорения поиска билетов по пассажирам
CREATE INDEX idx_ticket_passenger ON airport.Ticket(passenger_id);