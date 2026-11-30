-- Группа пользователей: Менеджер по продажам (Manager)
-- Файл: manager.sql

USE TourAgencyDB;
GO

-- 1. Поиск туров в определенную страну с сортировкой по цене (от дешёвых к дорогим)
SELECT tour_name, duration_days, base_price 
FROM Tours 
WHERE country_id = 1 
ORDER BY base_price ASC;
GO

-- 2. Полная информация об отелях с названием страны и категорией питания
SELECT h.hotel_name, h.stars, h.meal_type, c.country_name 
FROM Hotels h
JOIN Countries c ON h.country_id = c.country_id
ORDER BY c.country_name, h.stars DESC;
GO

-- 3. Поиск туров в заданном ценовом диапазоне с помощью переменных
DECLARE @MinPrice DECIMAL(10,2) = 70000.00, @MaxPrice DECIMAL(10,2) = 120000.00;
SELECT tour_name, base_price, duration_days 
FROM Tours 
WHERE base_price BETWEEN @MinPrice AND @MaxPrice;
GO

-- 4. Список отелей с категорией 5 звёзд и типом питания 'AI' (Всё включено)
SELECT hotel_name, country_id 
FROM Hotels 
WHERE stars = 5 AND meal_type = 'AI';
GO

-- 5. Регистрация нового клиента в базе данных
select *from Clients


INSERT INTO Clients (last_name, first_name, middle_name, passport, foreign_passport, phone, email)
VALUES (N'Федоров', N'Игорь', N'Сергеевич', N'631788899449', N'758901234', N'+79270000008', N'fedorov@mail.ru');

select *from Clients

GO


-- 6. Обновление контактного телефона клиента

select *from Clients

UPDATE Clients 
SET phone = N'+79279998866' 
WHERE client_id = 1;

select *from Clients


-- 7. Список вылетов на ближайший месяц по оформленным договорам
SELECT contract_id, start_date, end_date, total_price 
FROM Contracts 
WHERE start_date BETWEEN '2026-06-01' AND '2026-06-30'
ORDER BY start_date;
GO

-- 8. Поиск клиента по номеру паспорта
SELECT client_id, last_name, first_name, phone 
FROM Clients 
WHERE passport = N'6310111222';
GO

-- 9. Оформление нового договора с клиентом
select *from Contracts


INSERT INTO Contracts (contract_date, start_date, end_date, client_id, employee_id, tour_id, hotel_id, total_price)
VALUES ('2026-08-25', '2026-08-15', '2026-06-12', 2, 3, 3, 3, 199999.00);
GO

select *from Hotels

UPDATE Hotels 
SET meal_type = N'AI' 
WHERE hotel_id = 5;
GO
select *from Hotels