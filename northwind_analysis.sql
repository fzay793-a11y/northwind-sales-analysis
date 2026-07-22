-- ============================================
-- تحلیل فروش پایگاه داده Northwind
-- نویسنده: زینب فاتحی
-- ابزار: SQLite
-- ============================================
-- ساختار پایگاه داده:
-- Orders جدول مرکزی است و به Customers، Employees و Shippers وصل است
-- Order Details جزئیات هر سفارش را نشان می‌دهد
-- روی Employees می‌توان Self JOIN تعریف کرد (ستون ReportsTo)
-- Products از Categories و Suppliers می‌آید
-- ============================================


-- ============================================
-- بخش ۱: تحلیل مشتری
-- ============================================

-- کدام مشتری از کدام کشور بیشترین سفارش را داده است؟
SELECT Customers.CompanyName, Customers.Country, COUNT(Orders.OrderID) AS تعداد_سفارش
FROM Customers
JOIN Orders ON Customers.CustomerID = Orders.CustomerID
WHERE Customers.Country IS NOT NULL
GROUP BY Customers.CompanyName
ORDER BY تعداد_سفارش DESC;

-- کدام مشتری مدت زمان زیادی است که سفارشی ثبت نکرده است؟
SELECT Customers.CompanyName, Customers.Country, MAX(Orders.OrderDate) AS آخرین_سفارش
FROM Customers
LEFT JOIN Orders
ON Customers.CustomerID = Orders.CustomerID
GROUP BY Customers.CustomerID
ORDER BY آخرین_سفارش ASC;

-- میانگین سفارش مشتری‌ها چقدر است؟
WITH تعداد_سفارش AS (
    SELECT CustomerID, COUNT(OrderID) AS تعداد
    FROM Orders
    GROUP BY CustomerID
)
SELECT AVG(تعداد) FROM تعداد_سفارش;

-- کدام مشتری‌ها بالاتر از حد میانگین سفارش داده‌اند؟
WITH تعداد_سفارش AS (
    SELECT CustomerID, COUNT(OrderID) AS تعداد
    FROM Orders
    GROUP BY CustomerID
)
SELECT Customers.CompanyName, Customers.Country, تعداد_سفارش.تعداد
FROM تعداد_سفارش
JOIN Customers ON تعداد_سفارش.CustomerID = Customers.CustomerID
WHERE تعداد > (SELECT AVG(تعداد) FROM تعداد_سفارش)
ORDER BY تعداد DESC;


-- ============================================
-- بخش ۲: تحلیل جغرافیایی
-- ============================================

-- کدام منطقه بیشترین سفارش را داشته است؟
SELECT Customers.Region, COUNT(Orders.OrderID)
FROM Customers
JOIN Orders
ON Customers.CustomerID = Orders.CustomerID
GROUP BY Customers.Region
ORDER BY COUNT(Orders.OrderID) DESC;

-- هر کدام از کشورها چند شرکت دارند؟
SELECT Customers.Country, COUNT(DISTINCT Customers.CustomerID) AS تعداد_شرکت
FROM Customers
GROUP BY Customers.Country
ORDER BY تعداد_شرکت DESC;


-- ============================================
-- بخش ۳: تحلیل زمانی
-- ============================================

-- کدام ماه از هر سال بیشترین سفارش ثبت شده است؟
SELECT strftime('%Y', OrderDate) AS سال,
       strftime('%m', OrderDate) AS ماه,
       COUNT(OrderID) AS تعداد_سفارش
FROM Orders
GROUP BY سال, ماه
ORDER BY سال, تعداد_سفارش DESC;

-- روند فروش محصولات در یک بازه‌ی زمانی مشخص (نمونه: تیر ۲۰۱۲ / July 2012)
SELECT Products.ProductName,
       COUNT([Order Details].ProductID) AS تعداد_فروش
FROM Orders
JOIN [Order Details]
ON Orders.OrderID = [Order Details].OrderID
JOIN Products
ON [Order Details].ProductID = Products.ProductID
WHERE strftime('%Y', Orders.OrderDate) = '2012'
AND strftime('%m', Orders.OrderDate) = '07'
GROUP BY Products.ProductName
ORDER BY تعداد_فروش DESC;

-- کدام کشور بیشترین مقدار فروش را داشته است؟
SELECT Customers.Country, COUNT(Orders.OrderID) AS تعداد_سفارش,
       SUM([Order Details].UnitPrice * Quantity) AS مقدار_فروش
FROM Customers
JOIN Orders
ON Customers.CustomerID = Orders.CustomerID
JOIN [Order Details]
ON Orders.OrderID = [Order Details].OrderID
GROUP BY Customers.Country
ORDER BY مقدار_فروش DESC;

-- کدام تامین‌کننده بیشترین محصول را به شرکت می‌دهد؟
SELECT Suppliers.CompanyName, Suppliers.Country, COUNT(Products.ProductID) AS تعداد_محصول
FROM Suppliers
JOIN Products ON Suppliers.SupplierID = Products.SupplierID
GROUP BY Suppliers.SupplierID
ORDER BY تعداد_محصول DESC;


-- ============================================
-- بخش ۴: تحلیل کارمندان
-- ============================================

-- بهترین کارمند فروش چه کسی است؟
SELECT Employees.LastName, SUM([Order Details].UnitPrice) AS مقدار_فروش
FROM Employees
JOIN Orders ON Employees.EmployeeID = Orders.EmployeeID
JOIN [Order Details] ON Orders.OrderID = [Order Details].OrderID
GROUP BY Employees.LastName
ORDER BY مقدار_فروش DESC;


-- ============================================
-- بخش ۵: تحلیل حمل‌ونقل و محصولات
-- ============================================

-- سفارشات به کدام کشور بیشتر دیر تحویل داده شده؟
SELECT Customers.Country, COUNT(Orders.OrderID) AS تعداد_تاخیر
FROM Orders
JOIN Customers
ON Orders.CustomerID = Customers.CustomerID
WHERE Orders.ShippedDate > Orders.RequiredDate
GROUP BY Customers.Country
ORDER BY تعداد_تاخیر DESC;

-- کدام دسته محصول بیشترین فروش را داشته است؟
SELECT Categories.CategoryName,
       SUM([Order Details].Quantity * [Order Details].UnitPrice) AS مقدار_فروش
FROM Categories
JOIN Products
ON Categories.CategoryID = Products.CategoryID
JOIN [Order Details]
ON Products.ProductID = [Order Details].ProductID
GROUP BY Categories.CategoryName
ORDER BY مقدار_فروش DESC;
