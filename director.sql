
USE TourAgencyDB;
GO

SELECT e.last_name + ' ' + e.first_name AS employee, COUNT(c.contract_id) AS total_sales, SUM(c.total_price) AS total_revenue
FROM Employees e
JOIN Contracts c ON e.employee_id = c.employee_id
GROUP BY e.employee_id, e.last_name, e.first_name
ORDER BY total_revenue DESC;
GO

SELECT c.country_name, COUNT(cnt.contract_id) AS contracts_count
FROM Countries c
JOIN Tours t ON c.country_id = t.country_id
JOIN Contracts cnt ON t.tour_id = cnt.tour_id
GROUP BY c.country_name
HAVING COUNT(cnt.contract_id) >= 1;
GO

DECLARE @StartDate DATE = '2026-05-01', @EndDate DATE = '2026-05-31';
SELECT SUM(total_price) AS period_revenue, COUNT(*) AS total_contracts
FROM Contracts
WHERE contract_date BETWEEN @StartDate AND @EndDate;
GO

SELECT cl.last_name, cl.first_name, SUM(cnt.total_price) AS client_total
FROM Clients cl
JOIN Contracts cnt ON cl.client_id = cnt.client_id
GROUP BY cl.client_id, cl.last_name, cl.first_name
HAVING SUM(cnt.total_price) > (SELECT AVG(total_price) FROM Contracts);
GO

SELECT payment_method, COUNT(*) AS payments_count, SUM(amount) AS total_amount
FROM Payments
GROUP BY payment_method;
GO

select * from Payments

DELETE FROM Payments 
WHERE amount <= 50000;
GO

select * from Tours

UPDATE Tours 
SET base_price = base_price * 1.10 
WHERE country_id = 3;
GO



select * from Contracts

DELETE FROM Contracts 
WHERE contract_date < '2026-05-20';
GO
select * from Contracts


SELECT country_id, AVG(duration_days) AS avg_duration, AVG(base_price) AS avg_price 
FROM Tours 
GROUP BY country_id;
GO

SELECT tour_name 
FROM Tours 
WHERE tour_id NOT IN (SELECT DISTINCT tour_id FROM Contracts);
GO
