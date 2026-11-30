USE TourAgencyDB;
GO

-- ============================================================================
-- ЛАБОРАТОРНАЯ РАБОТА № 6: ХРАНИМЫЕ ПРОЦЕДУРЫ (СОЗДАНИЕ И ПРОВЕРКА)
-- База данных: TourAgencyDB (MS SQL Server / T-SQL)
-- ============================================================================

-- ----------------------------------------------------------------------------
-- 1. ГРУППА ПОЛЬЗОВАТЕЛЕЙ: МЕНЕДЖЕР ПО ПРОДАЖАМ (MANAGER)
-- ----------------------------------------------------------------------------

-- Процедура 1: Добавление нового клиента
IF OBJECT_ID('dbo.sp_Manager_AddClient', 'P') IS NOT NULL
    DROP PROCEDURE dbo.sp_Manager_AddClient;
GO
CREATE PROCEDURE dbo.sp_Manager_AddClient
    @LastName NVARCHAR(50),
    @FirstName NVARCHAR(50),
    @MiddleName NVARCHAR(50) = NULL,
    @Passport NVARCHAR(20),
    @ForeignPassport NVARCHAR(20) = NULL,
    @Phone NVARCHAR(20),
    @Email NVARCHAR(100) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO dbo.Clients (last_name, first_name, middle_name, passport, foreign_passport, phone, email)
    VALUES (@LastName, @FirstName, @MiddleName, @Passport, @ForeignPassport, @Phone, @Email);
END;
GO

-- Процедура 2: Оформление нового договора с текущей датой оформления
IF OBJECT_ID('dbo.sp_Manager_CreateContract', 'P') IS NOT NULL
    DROP PROCEDURE dbo.sp_Manager_CreateContract;
GO
CREATE PROCEDURE dbo.sp_Manager_CreateContract
    @StartDate DATE,
    @EndDate DATE,
    @ClientId INT,
    @EmployeeId INT,
    @TourId INT,
    @HotelId INT,
    @TotalPrice DECIMAL(10, 2)
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO dbo.Contracts (contract_date, start_date, end_date, client_id, employee_id, tour_id, hotel_id, total_price)
    VALUES (CAST(GETDATE() AS DATE), @StartDate, @EndDate, @ClientId, @EmployeeId, @TourId, @HotelId, @TotalPrice);
END;
GO

-- Процедура 3: Поиск туров по стране и максимальной стоимости
IF OBJECT_ID('dbo.sp_Manager_SearchTours', 'P') IS NOT NULL
    DROP PROCEDURE dbo.sp_Manager_SearchTours;
GO
CREATE PROCEDURE dbo.sp_Manager_SearchTours
    @CountryId INT,
    @MaxPrice DECIMAL(10, 2)
AS
BEGIN
    SET NOCOUNT ON;
    SELECT tour_id, tour_name, duration_days, base_price
    FROM dbo.Tours
    WHERE country_id = @CountryId AND base_price <= @MaxPrice
    ORDER BY base_price ASC;
END;
GO

-- Процедура 4: Обновление контактного телефона клиента
IF OBJECT_ID('dbo.sp_Manager_UpdateClientPhone', 'P') IS NOT NULL
    DROP PROCEDURE dbo.sp_Manager_UpdateClientPhone;
GO
CREATE PROCEDURE dbo.sp_Manager_UpdateClientPhone
    @ClientId INT,
    @NewPhone NVARCHAR(20)
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE dbo.Clients
    SET phone = @NewPhone
    WHERE client_id = @ClientId;
END;
GO

-- Процедура 5: Регистрация платежа по договору
IF OBJECT_ID('dbo.sp_Manager_RegisterPayment', 'P') IS NOT NULL
    DROP PROCEDURE dbo.sp_Manager_RegisterPayment;
GO
CREATE PROCEDURE dbo.sp_Manager_RegisterPayment
    @ContractId INT,
    @Amount DECIMAL(10, 2),
    @PaymentMethod NVARCHAR(30) = N'Карта'
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO dbo.Payments (contract_id, payment_date, amount, payment_method)
    VALUES (@ContractId, CAST(GETDATE() AS DATE), @Amount, @PaymentMethod);
END;
GO

-- ----------------------------------------------------------------------------
-- 2. ГРУППА ПОЛЬЗОВАТЕЛЕЙ: РУКОВОДИТЕЛЬ (DIRECTOR)
-- ----------------------------------------------------------------------------

-- Процедура 6: Расчет количества договоров и выручки за период
IF OBJECT_ID('dbo.sp_Director_GetRevenueByPeriod', 'P') IS NOT NULL
    DROP PROCEDURE dbo.sp_Director_GetRevenueByPeriod;
GO
CREATE PROCEDURE dbo.sp_Director_GetRevenueByPeriod
    @StartDate DATE,
    @EndDate DATE
AS
BEGIN
    SET NOCOUNT ON;
    SELECT COUNT(contract_id) AS total_contracts,
           ISNULL(SUM(total_price), 0.00) AS total_revenue
    FROM dbo.Contracts
    WHERE contract_date BETWEEN @StartDate AND @EndDate;
END;
GO

-- Процедура 7: Изменение цены тура на заданный процент
IF OBJECT_ID('dbo.sp_Director_UpdateTourPrice', 'P') IS NOT NULL
    DROP PROCEDURE dbo.sp_Director_UpdateTourPrice;
GO
CREATE PROCEDURE dbo.sp_Director_UpdateTourPrice
    @TourId INT,
    @PercentChange DECIMAL(5, 2)
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE dbo.Tours
    SET base_price = CAST(base_price * (1.0 + @PercentChange / 100.0) AS DECIMAL(10, 2))
    WHERE tour_id = @TourId;
END;
GO

-- Процедура 8: Удаление старых договоров до указанной даты
IF OBJECT_ID('dbo.sp_Director_DeleteOldContracts', 'P') IS NOT NULL
    DROP PROCEDURE dbo.sp_Director_DeleteOldContracts;
GO
CREATE PROCEDURE dbo.sp_Director_DeleteOldContracts
    @BeforeDate DATE
AS
BEGIN
    SET NOCOUNT ON;
    DELETE FROM dbo.Contracts
    WHERE contract_date < @BeforeDate;
END;
GO

-- Процедура 9: Статистика эффективности работы сотрудника
IF OBJECT_ID('dbo.sp_Director_EmployeePerformance', 'P') IS NOT NULL
    DROP PROCEDURE dbo.sp_Director_EmployeePerformance;
GO
CREATE PROCEDURE dbo.sp_Director_EmployeePerformance
    @EmployeeId INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT e.employee_id,
           e.last_name + N' ' + e.first_name AS employee_name,
           COUNT(c.contract_id) AS contracts_count,
           ISNULL(SUM(c.total_price), 0.00) AS total_sales
    FROM dbo.Employees e
    LEFT JOIN dbo.Contracts c ON e.employee_id = c.employee_id
    WHERE e.employee_id = @EmployeeId
    GROUP BY e.employee_id, e.last_name, e.first_name;
END;
GO

-- Процедура 10: Добавление нового тура в каталог
IF OBJECT_ID('dbo.sp_Director_AddNewTour', 'P') IS NOT NULL
    DROP PROCEDURE dbo.sp_Director_AddNewTour;
GO
CREATE PROCEDURE dbo.sp_Director_AddNewTour
    @TourName NVARCHAR(150),
    @DurationDays INT,
    @BasePrice DECIMAL(10, 2),
    @CountryId INT
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO dbo.Tours (tour_name, duration_days, base_price, country_id)
    VALUES (@TourName, @DurationDays, @BasePrice, @CountryId);
END;
GO

-- ----------------------------------------------------------------------------
-- 3. ГРУППА ПОЛЬЗОВАТЕЛЕЙ: КЛИЕНТ (CLIENT)
-- ----------------------------------------------------------------------------

-- Процедура 11: Список доступных туров до заданной стоимости
IF OBJECT_ID('dbo.sp_Client_GetAvailableTours', 'P') IS NOT NULL
    DROP PROCEDURE dbo.sp_Client_GetAvailableTours;
GO
CREATE PROCEDURE dbo.sp_Client_GetAvailableTours
    @MaxPrice DECIMAL(10, 2)
AS
BEGIN
    SET NOCOUNT ON;
    SELECT t.tour_name,
           c.country_name,
           t.duration_days,
           t.base_price
    FROM dbo.Tours t
    JOIN dbo.Countries c ON t.country_id = c.country_id
    WHERE t.base_price <= @MaxPrice
    ORDER BY t.base_price ASC;
END;
GO

-- Процедура 12: Поиск отелей по названию страны
IF OBJECT_ID('dbo.sp_Client_GetHotelsByCountry', 'P') IS NOT NULL
    DROP PROCEDURE dbo.sp_Client_GetHotelsByCountry;
GO
CREATE PROCEDURE dbo.sp_Client_GetHotelsByCountry
    @CountryName NVARCHAR(100)
AS
BEGIN
    SET NOCOUNT ON;
    SELECT h.hotel_name,
           h.stars,
           h.meal_type
    FROM dbo.Hotels h
    JOIN dbo.Countries c ON h.country_id = c.country_id
    WHERE c.country_name = @CountryName
    ORDER BY h.stars DESC, h.hotel_name ASC;
END;
GO

-- Процедура 13: История договоров клиента по номеру паспорта
IF OBJECT_ID('dbo.sp_Client_GetMyContracts', 'P') IS NOT NULL
    DROP PROCEDURE dbo.sp_Client_GetMyContracts;
GO
CREATE PROCEDURE dbo.sp_Client_GetMyContracts
    @Passport NVARCHAR(20)
AS
BEGIN
    SET NOCOUNT ON;
    SELECT cnt.contract_id,
           cnt.contract_date,
           cnt.start_date,
           cnt.end_date,
           t.tour_name,
           cnt.total_price
    FROM dbo.Contracts cnt
    JOIN dbo.Clients cl ON cnt.client_id = cl.client_id
    JOIN dbo.Tours t ON cnt.tour_id = t.tour_id
    WHERE cl.passport = @Passport
    ORDER BY cnt.start_date DESC;
END;
GO

-- Процедура 14: Подбор отелей по минимальной звездности и типу питания
IF OBJECT_ID('dbo.sp_Client_FilterHotelsByStars', 'P') IS NOT NULL
    DROP PROCEDURE dbo.sp_Client_FilterHotelsByStars;
GO
CREATE PROCEDURE dbo.sp_Client_FilterHotelsByStars
    @MinStars INT,
    @MealType NVARCHAR(20)
AS
BEGIN
    SET NOCOUNT ON;
    SELECT hotel_name,
           stars,
           meal_type
    FROM dbo.Hotels
    WHERE stars >= @MinStars AND meal_type = @MealType
    ORDER BY stars DESC, hotel_name ASC;
END;
GO

-- Процедура 15: Поиск сведений о туре по фрагменту названия
IF OBJECT_ID('dbo.sp_Client_GetTourDetails', 'P') IS NOT NULL
    DROP PROCEDURE dbo.sp_Client_GetTourDetails;
GO
CREATE PROCEDURE dbo.sp_Client_GetTourDetails
    @TourName NVARCHAR(150)
AS
BEGIN
    SET NOCOUNT ON;
    SELECT t.tour_name,
           c.country_name,
           t.duration_days,
           t.base_price,
           c.visa_required
    FROM dbo.Tours t
    JOIN dbo.Countries c ON t.country_id = c.country_id
    WHERE t.tour_name LIKE N'%' + @TourName + N'%';
END;
GO

-- ============================================================================
-- ПРОВЕРКА РАБОТЫ ВСЕХ ХРАНИМЫХ ПРОЦЕДУР
-- ============================================================================

PRINT '=== 1. ПРОВЕРКА ПРОЦЕДУР: МЕНЕДЖЕР ПО ПРОДАЖАМ (MANAGER) ===';

EXEC dbo.sp_Manager_AddClient
    @LastName = N'Григорьев',
    @FirstName = N'Максим',
    @MiddleName = N'Андреевич',
    @Passport = N'6319998877',
    @ForeignPassport = N'759988776',
    @Phone = N'+79271112233',
    @Email = N'grigoriev@mail.ru';
SELECT TOP 1 * FROM dbo.Clients ORDER BY client_id DESC;

EXEC dbo.sp_Manager_CreateContract
    @StartDate = '2026-07-01',
    @EndDate = '2026-07-10',
    @ClientId = 1,
    @EmployeeId = 2,
    @TourId = 1,
    @HotelId = 1,
    @TotalPrice = 85000.00;
SELECT TOP 1 * FROM dbo.Contracts ORDER BY contract_id DESC;

EXEC dbo.sp_Manager_SearchTours @CountryId = 1, @MaxPrice = 95000.00;

EXEC dbo.sp_Manager_UpdateClientPhone @ClientId = 1, @NewPhone = N'+79270001122';
SELECT client_id, last_name, first_name, phone FROM dbo.Clients WHERE client_id = 1;

EXEC dbo.sp_Manager_RegisterPayment @ContractId = 1, @Amount = 42500.00, @PaymentMethod = N'Карта';
SELECT TOP 1 * FROM dbo.Payments ORDER BY payment_id DESC;

PRINT '=== 2. ПРОВЕРКА ПРОЦЕДУР: РУКОВОДИТЕЛЬ (DIRECTOR) ===';

EXEC dbo.sp_Director_GetRevenueByPeriod @StartDate = '2026-05-01', @EndDate = '2026-12-31';

EXEC dbo.sp_Director_UpdateTourPrice @TourId = 1, @PercentChange = 5.00;
SELECT tour_id, tour_name, base_price FROM dbo.Tours WHERE tour_id = 1;

EXEC dbo.sp_Director_DeleteOldContracts @BeforeDate = '2024-01-01';

EXEC dbo.sp_Director_EmployeePerformance @EmployeeId = 2;

EXEC dbo.sp_Director_AddNewTour
    @TourName = N'Вечерний Стамбул',
    @DurationDays = 4,
    @BasePrice = 45000.00,
    @CountryId = 1;
SELECT TOP 1 * FROM dbo.Tours ORDER BY tour_id DESC;

PRINT '=== 3. ПРОВЕРКА ПРОЦЕДУР: КЛИЕНТ (CLIENT) ===';

EXEC dbo.sp_Client_GetAvailableTours @MaxPrice = 90000.00;

EXEC dbo.sp_Client_GetHotelsByCountry @CountryName = N'Египет';

EXEC dbo.sp_Client_GetMyContracts @Passport = N'6310111222';

EXEC dbo.sp_Client_FilterHotelsByStars @MinStars = 5, @MealType = N'AI';

EXEC dbo.sp_Client_GetTourDetails @TourName = N'Дубай';
GO
