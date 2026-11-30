USE TourAgencyDB;
GO

SELECT tour_name, duration_days, base_price 
FROM Tours 
WHERE base_price < 100000.00;
GO

SELECT hotel_name, meal_type 
FROM Hotels 
WHERE stars = 5;
GO

SELECT t.tour_name, c.country_name, t.base_price 
FROM Tours t
JOIN Countries c ON t.country_id = c.country_id
WHERE c.visa_required = 0;
GO

SELECT hotel_name, stars, meal_type 
FROM Hotels 
WHERE hotel_name LIKE N'%Rixos%';
GO

SELECT tour_name, duration_days, base_price 
FROM Tours 
WHERE duration_days BETWEEN 7 AND 10;
GO

SELECT country_name, visa_required 
FROM Countries;
GO

SELECT contract_id, start_date, end_date, total_price 
FROM Contracts 
WHERE client_id = 1;
GO

SELECT hotel_name, stars 
FROM Hotels 
WHERE country_id = 1 AND meal_type = N'AI';
GO

SELECT payment_date, amount, payment_method 
FROM Payments 
WHERE contract_id = 1;
GO

SELECT tour_name, duration_days, base_price 
FROM Tours 
ORDER BY duration_days DESC;
GO
