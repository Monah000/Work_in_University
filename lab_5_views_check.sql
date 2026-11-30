USE TourAgencyDB;
GO

-- ============================================================
-- ЛАБОРАТОРНАЯ РАБОТА № 5: СОЗДАНИЕ И ПРОВЕРКА ПРЕДСТАВЛЕНИЙ
-- ============================================================

-- ------------------------------------------------------------
-- ГРУППА ПОЛЬЗОВАТЕЛЕЙ: МЕНЕДЖЕР ПО ПРОДАЖАМ (MANAGER)
-- ------------------------------------------------------------

-- Представление 1: Каталог туров со странами
IF OBJECT_ID('vw_Manager_TourCatalog', 'V') IS NOT NULL DROP VIEW vw_Manager_TourCatalog;
GO
CREATE VIEW vw_Manager_TourCatalog AS
SELECT t.tour_id, t.tour_name, c.country_name, t.duration_days, t.base_price, c.visa_required
FROM Tours t JOIN Countries c ON t.country_id = c.country_id;
GO

-- Представление 2: Список отелей со звездностью и типом питания
IF OBJECT_ID('vw_Manager_HotelsList', 'V') IS NOT NULL DROP VIEW vw_Manager_HotelsList;
GO
CREATE VIEW vw_Manager_HotelsList AS
SELECT h.hotel_id, h.hotel_name, h.stars, h.meal_type, c.country_name
FROM Hotels h JOIN Countries c ON h.country_id = c.country_id;
GO

-- Представление 3: Сводка активных договоров
IF OBJECT_ID('vw_Manager_ActiveContracts', 'V') IS NOT NULL DROP VIEW vw_Manager_ActiveContracts;
GO
CREATE VIEW vw_Manager_ActiveContracts AS
SELECT cnt.contract_id, cnt.contract_date, 
       cl.last_name + ' ' + cl.first_name AS client_name,
       emp.last_name + ' ' + emp.first_name AS employee_name, 
       t.tour_name, h.hotel_name, cnt.total_price
FROM Contracts cnt
JOIN Clients cl ON cnt.client_id = cl.client_id
JOIN Employees emp ON cnt.employee_id = emp.employee_id
JOIN Tours t ON cnt.tour_id = t.tour_id
JOIN Hotels h ON cnt.hotel_id = h.hotel_id;
GO

-- Представление 4: Контактные данные клиентов
IF OBJECT_ID('vw_Manager_ClientsContacts', 'V') IS NOT NULL DROP VIEW vw_Manager_ClientsContacts;
GO
CREATE VIEW vw_Manager_ClientsContacts AS
SELECT client_id, last_name, first_name, passport, foreign_passport, phone, email
FROM Clients;
GO

-- Представление 5: Ближайшие вылеты
IF OBJECT_ID('vw_Manager_UpcomingTours', 'V') IS NOT NULL DROP VIEW vw_Manager_UpcomingTours;
GO
CREATE VIEW vw_Manager_UpcomingTours AS
SELECT contract_id, start_date, end_date, tour_id, client_id, total_price
FROM Contracts
WHERE start_date >= GETDATE();
GO

-- ------------------------------------------------------------
-- ГРУППА ПОЛЬЗОВАТЕЛЕЙ: РУКОВОДИТЕЛЬ (DIRECTOR)
-- ------------------------------------------------------------

-- Представление 6: Аналитический отчет по продажам менеджеров
IF OBJECT_ID('vw_Director_SalesReport', 'V') IS NOT NULL DROP VIEW vw_Director_SalesReport;
GO
CREATE VIEW vw_Director_SalesReport AS
SELECT e.employee_id, e.last_name + ' ' + e.first_name AS employee_name,
       COUNT(c.contract_id) AS total_contracts, ISNULL(SUM(c.total_price), 0) AS total_revenue
FROM Employees e LEFT JOIN Contracts c ON e.employee_id = c.employee_id
GROUP BY e.employee_id, e.last_name, e.first_name;
GO

-- Представление 7: Популярность направлений по продажам
IF OBJECT_ID('vw_Director_CountryPopularity', 'V') IS NOT NULL DROP VIEW vw_Director_CountryPopularity;
GO
CREATE VIEW vw_Director_CountryPopularity AS
SELECT c.country_name, COUNT(cnt.contract_id) AS total_sales, SUM(cnt.total_price) AS total_revenue
FROM Countries c
JOIN Tours t ON c.country_id = t.country_id
JOIN Contracts cnt ON t.tour_id = cnt.tour_id
GROUP BY c.country_name;
GO

-- Представление 8: Статистика по способам оплаты
IF OBJECT_ID('vw_Director_PaymentStats', 'V') IS NOT NULL DROP VIEW vw_Director_PaymentStats;
GO
CREATE VIEW vw_Director_PaymentStats AS
SELECT payment_method, COUNT(payment_id) AS payments_count, SUM(amount) AS total_amount
FROM Payments
GROUP BY payment_method;
GO

-- Представление 9: Реестр договоров с задолженностью
IF OBJECT_ID('vw_Director_UnpaidContracts', 'V') IS NOT NULL DROP VIEW vw_Director_UnpaidContracts;
GO
CREATE VIEW vw_Director_UnpaidContracts AS
SELECT c.contract_id, c.total_price, ISNULL(SUM(p.amount), 0) AS paid_amount,
       (c.total_price - ISNULL(SUM(p.amount), 0)) AS debt
FROM Contracts c LEFT JOIN Payments p ON c.contract_id = p.contract_id
GROUP BY c.contract_id, c.total_price
HAVING ISNULL(SUM(p.amount), 0) < c.total_price;
GO

-- Представление 10: Рейтинг постоянных клиентов
IF OBJECT_ID('vw_Director_TopClients', 'V') IS NOT NULL DROP VIEW vw_Director_TopClients;
GO
CREATE VIEW vw_Director_TopClients AS
SELECT cl.client_id, cl.last_name + ' ' + cl.first_name AS client_name,
       COUNT(cnt.contract_id) AS contracts_count, SUM(cnt.total_price) AS total_spent
FROM Clients cl JOIN Contracts cnt ON cl.client_id = cnt.client_id
GROUP BY cl.client_id, cl.last_name, cl.first_name;
GO

-- ------------------------------------------------------------
-- ГРУППА ПОЛЬЗОВАТЕЛЕЙ: КЛИЕНТ (CLIENT)
-- ------------------------------------------------------------

-- Представление 11: Публичный каталог туров
IF OBJECT_ID('vw_Client_PublicCatalog', 'V') IS NOT NULL DROP VIEW vw_Client_PublicCatalog;
GO
CREATE VIEW vw_Client_PublicCatalog AS
SELECT t.tour_name, c.country_name, t.duration_days, t.base_price
FROM Tours t JOIN Countries c ON t.country_id = c.country_id;
GO

-- Представление 12: Публичный каталог отелей
IF OBJECT_ID('vw_Client_PublicHotels', 'V') IS NOT NULL DROP VIEW vw_Client_PublicHotels;
GO
CREATE VIEW vw_Client_PublicHotels AS
SELECT hotel_name, stars, meal_type
FROM Hotels;
GO

-- Представление 13: Справочник стран с визовым режимом
IF OBJECT_ID('vw_Client_VisaCountries', 'V') IS NOT NULL DROP VIEW vw_Client_VisaCountries;
GO
CREATE VIEW vw_Client_VisaCountries AS
SELECT country_name, visa_required
FROM Countries;
GO

-- Представление 14: Отели с системой «Всё включено»
IF OBJECT_ID('vw_Client_AllInclusiveHotels', 'V') IS NOT NULL DROP VIEW vw_Client_AllInclusiveHotels;
GO
CREATE VIEW vw_Client_AllInclusiveHotels AS
SELECT hotel_name, stars
FROM Hotels
WHERE meal_type = 'AI';
GO

-- Представление 15: Бюджетные туры (до 90 000 руб.)
IF OBJECT_ID('vw_Client_BudgetTours', 'V') IS NOT NULL DROP VIEW vw_Client_BudgetTours;
GO
CREATE VIEW vw_Client_BudgetTours AS
SELECT tour_name, duration_days, base_price
FROM Tours
WHERE base_price <= 90000.00;
GO

-- ============================================================
-- БЛОК ПРОВЕРКИ И ВЫЗОВА ВСЕХ ПРЕДСТАВЛЕНИЙ
-- ============================================================

PRINT '--- ПРОВЕРКА ПРЕДСТАВЛЕНИЙ МЕНЕДЖЕРА ---';
SELECT * FROM vw_Manager_TourCatalog;
SELECT * FROM vw_Manager_HotelsList ORDER BY country_name, stars DESC;
SELECT * FROM vw_Manager_ActiveContracts;
SELECT * FROM vw_Manager_ClientsContacts;
SELECT * FROM vw_Manager_UpcomingTours ORDER BY start_date;

PRINT '--- ПРОВЕРКА ПРЕДСТАВЛЕНИЙ РУКОВОДИТЕЛЯ ---';
SELECT * FROM vw_Director_SalesReport ORDER BY total_revenue DESC;
SELECT * FROM vw_Director_CountryPopularity;
SELECT * FROM vw_Director_PaymentStats;
SELECT * FROM vw_Director_UnpaidContracts;
SELECT * FROM vw_Director_TopClients ORDER BY total_spent DESC;

PRINT '--- ПРОВЕРКА ПРЕДСТАВЛЕНИЙ КЛИЕНТА ---';
SELECT * FROM vw_Client_PublicCatalog;
SELECT * FROM vw_Client_PublicHotels WHERE stars >= 4;
SELECT * FROM vw_Client_VisaCountries;
SELECT * FROM vw_Client_AllInclusiveHotels;
SELECT * FROM vw_Client_BudgetTours ORDER BY base_price ASC;
GO
